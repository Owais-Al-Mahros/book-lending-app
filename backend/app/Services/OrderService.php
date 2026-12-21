<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Book;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;
use Illuminate\Auth\Access\AuthorizationException;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class OrderService
{
    private const MAX_ACTIVE_BOOKS = 10;

    public function getOrders(User $user, int $perPage = 12, ?string $status = null, ?string $paymentStatus = null): LengthAwarePaginator
    {
        $query = Order::query();

        if ($user->role === 'borrower') {
            $query->where('user_id', $user->id);
        } elseif ($user->role === 'owner') {
            $query->whereIn('payment_status', [
                PaymentStatus::Paid,
                PaymentStatus::RefundPending,
                PaymentStatus::Refunded,
                PaymentStatus::RefundFailed,
            ])->with('user:id,name,phone');
        } else {
            throw new AuthorizationException('Access denied.');
        }

        if ($status !== null) {
            $query->where('status', $status);
        }

        if ($paymentStatus !== null) {
            $query->where('payment_status', $paymentStatus);
        }

        return $query->with('orderItems.book')->latest()->paginate($perPage)->withQueryString();
    }

    public function getOrder(Order $order): Order
    {
        return $order->load([
            'orderItems.book',
            'user:id,name,phone',
        ]);
    }

    public function createOrder(User $user, array $data): Order
    {
        $items = array_map(function ($item) {
            $item['book_id'] = (int) $item['book_id'];
            $item['quantity'] = (int) $item['quantity'];
            $item['borrowing_days'] = (int) $item['borrowing_days'];

            return $item;
        }, $data['items']);

        if ($this->hasDuplicateItems($items)) {
            throw ValidationException::withMessages([
                'items' => ['Duplicate book and borrowing days combinations are not allowed.'],
            ]);
        }

        $quantities = $this->aggregateQuantities($items);

        $requestedQuantity = array_sum($quantities);

        return DB::transaction(function () use (
            $user,
            $items,
            $quantities,
            $requestedQuantity,
            $data
        ) {
            User::query()->whereKey($user->id)->lockForUpdate()->firstOrFail();

            $books = Book::query()->whereIn('id', array_keys($quantities))
                ->orderBy('id')->lockForUpdate()->get()->keyBy('id');

            if ($this->hasOverdueBooks($user)) {
                throw ValidationException::withMessages([
                    'items' => ['You must return your overdue books before placing a new order.'],
                ]);
            }

            $activeQuantity = $this->getActiveBorrowedQuantity($user);

            if ($activeQuantity + $requestedQuantity > self::MAX_ACTIVE_BOOKS) {
                throw ValidationException::withMessages([
                    'items' => ['You cannot borrow more than '.self::MAX_ACTIVE_BOOKS.' books at a time.',
                    ],    ]);
            }

            if ($books->count() !== count($quantities)) {
                throw ValidationException::withMessages([
                    'items' => ['One or more requested books are no longer available.'],
                ]);
            }

            foreach ($quantities as $bookId => $quantity) {
                $book = $books[$bookId];

                $reservedQuantity = $this->getReservedQuantity($bookId);

                $orderableQuantity = $book->available_quantity - $reservedQuantity;

                if ($quantity > $orderableQuantity) {
                    throw ValidationException::withMessages([
                        'items' => [
                            'Insufficient stock for book: '.$book->title,
                        ],
                    ]);
                }
            }
            $itemPrices = [];
            $total = '0.00';

            foreach ($items as $index => $item) {
                $book = $books[$item['book_id']];

                $price = $this->calculateItemPrice(
                    $book,
                    $item['borrowing_days']
                );

                if (bccomp($price, '99999999.99', 2) > 0) {
                    throw ValidationException::withMessages([
                        "items.$index.borrowing_days" => [
                            'The calculated price exceeds the maximum allowed price for book: '.$book->title,
                        ],
                    ]);
                }

                if (bccomp($price, (string) $item['expected_price'], 2) !== 0) {
                    throw ValidationException::withMessages([
                        "items.$index.expected_price" => [
                            'The price has changed for book: '.$book->title,
                        ],
                    ]);
                }

                $itemPrices[$index] = $price;

                $subtotal = bcmul($price, (string) $item['quantity'], 2);
                $total = bcadd($total, $subtotal, 2);
            }

            $this->ensureTotalIsPayable($total);
            $order = new Order;
            $order->user_id = $user->id;
            $order->status = OrderStatus::PendingPayment;
            $order->payment_status = PaymentStatus::Unpaid;
            $order->delivery_address = $data['delivery_address'];
            $order->payment_idempotency_key = (string) Str::uuid();
            $order->payment_expires_at = now()->addMinutes(15);

            $order->save();

            foreach ($items as $index => $item) {
                $orderItem = new OrderItem;

                $orderItem->book_id = $item['book_id'];
                $orderItem->quantity = $item['quantity'];
                $orderItem->price = $itemPrices[$index];
                $orderItem->borrowing_days = $item['borrowing_days'];
                $orderItem->returned_quantity = 0;

                $order->orderItems()->save($orderItem);
            }

            return $order->load('orderItems.book');
        }, 3);
    }

    public function calculateOrderTotal(Order $order): string
    {
        $total = '0.00';
        foreach ($order->orderItems as $item) {
            $subtotal = bcmul($item->price, (string) $item->quantity, 2);
            $total = bcadd($total, $subtotal, 2);
        }

        return $total;
    }

    private function hasOverdueBooks(User $user): bool
    {
        return $user->orders()->where('status', OrderStatus::Received)
            ->whereHas('orderItems', function ($query) {
                $query->where('return_date', '<', now()->toDateString())
                    ->whereColumn('returned_quantity', '<', 'quantity');
            })->exists();
    }

    private function getActiveBorrowedQuantity(User $user): int
    {
        return (int) OrderItem::query()
            ->whereHas('order', function ($query) use ($user) {
                $query->where('user_id', $user->id)
                    ->whereIn('status', [
                        OrderStatus::PendingPayment,
                        OrderStatus::Preparing,
                        OrderStatus::Sent,
                        OrderStatus::Received,
                    ]);
            })
            ->sum(DB::raw('quantity - returned_quantity'));
    }

    private function hasDuplicateItems(array $items): bool
    {
        $seen = [];
        foreach ($items as $item) {
            $key = $item['book_id'].'_'.$item['borrowing_days'];
            if (isset($seen[$key])) {
                return true;
            }
            $seen[$key] = true;
        }

        return false;
    }

    private function aggregateQuantities(array $items): array
    {
        $quantities = [];
        foreach ($items as $item) {
            $bookId = $item['book_id'];
            $quantity = $item['quantity'];
            $quantities[$bookId] = ($quantities[$bookId] ?? 0) + $quantity;
        }

        return $quantities;
    }

    private function getReservedQuantity(int $bookId): int
    {
        return (int) OrderItem::query()
            ->where('book_id', $bookId)
            ->whereHas('order', function ($query) {
                $query->whereIn('status', [
                    OrderStatus::PendingPayment,
                    OrderStatus::Preparing,
                ]);
            })
            ->sum('quantity');
    }

    private function calculateItemPrice(Book $book, int $borrowingDays): string
    {
        return bcmul($book->price, (string) $borrowingDays, 2);
    }

    public function ensureTotalIsPayable(string $total): void
    {
        if (
            bccomp($total, '0.50', 2) < 0 ||
            bccomp($total, '999999.99', 2) > 0
        ) {
            throw ValidationException::withMessages([
                'order' => ['The order total is outside the supported payment range.'],
            ]);
        }
    }

    public function markAsPaid(int $orderId, string $intentId, int $amountReceived, string $currency): void
    {
        $order = Order::query()->whereKey($orderId)->lockForUpdate()->firstOrFail();

        if ($order->stripe_payment_intent_id !== $intentId) {
            throw new \RuntimeException('Payment intent mismatch.');
        }

        $total = $this->calculateOrderTotal($order);
        $expectedAmount = (int) bcmul($total, '100', 0);

        if ($amountReceived !== $expectedAmount || $currency !== 'usd') {
            throw new \RuntimeException('Payment amount or currency mismatch.');
        }

        if (in_array($order->payment_status, [
            PaymentStatus::Paid,
            PaymentStatus::RefundPending,
            PaymentStatus::Refunded,
            PaymentStatus::RefundFailed,
        ], true)) {
            return;
        }

        if ($order->status !== OrderStatus::PendingPayment ||
            $order->payment_status !== PaymentStatus::Unpaid) {
            throw new \RuntimeException('Invalid order state for payment.');
        }

        $order->payment_status = PaymentStatus::Paid;
        $order->status = OrderStatus::Preparing;
        $order->save();
    }

    public function updateStatus(Order $order, OrderStatus $newStatus): Order
    {
        return DB::transaction(function () use ($order, $newStatus) {
            $order = Order::query()->whereKey($order->id)->lockForUpdate()->firstOrFail();

            if ($order->payment_status !== PaymentStatus::Paid) {
                throw ValidationException::withMessages([
                    'status' => ['The order has not been paid.'],
                ]);
            }

            if ($order->status === OrderStatus::Preparing && $newStatus === OrderStatus::Sent) {
                $this->markAsSent($order);
            } elseif ($order->status === OrderStatus::Sent && $newStatus === OrderStatus::Received) {
                $this->markAsReceived($order);
            } else {
                throw ValidationException::withMessages(['status' => ['Invalid order status transition.']]);
            }

            $order->status = $newStatus;
            $order->save();

            return $order->load([
                'orderItems.book',
                'user:id,name,phone',
            ]);

        }, 3);
    }

    private function markAsSent(Order $order): void
    {
        $quantities = $this->aggregateQuantities($order->orderItems()->get()->toArray());

        $books = Book::withTrashed()
            ->whereIn('id', array_keys($quantities))
            ->orderBy('id')
            ->lockForUpdate()
            ->get()
            ->keyBy('id');

        foreach ($quantities as $bookId => $quantity) {
            $book = $books[$bookId];

            if ($book->available_quantity < $quantity) {
                throw ValidationException::withMessages(['status' => ['Insufficient stock for book: '.$book->title]]);
            }

            $book->available_quantity -= $quantity;
            $book->save();
        }
    }

    private function markAsReceived(Order $order): void
    {
        $receivedDate = today();

        foreach ($order->orderItems as $item) {
            $item->return_date = $receivedDate->copy()->addDays($item->borrowing_days);
            $item->save();
        }
    }

    public function returnBooks(Order $order, int $itemId, int $quantity): Order
    {
        return DB::transaction(function () use (
            $order, $itemId, $quantity
        ) {
            $order = Order::query()
                ->whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($order->status !== OrderStatus::Received ||
            $order->payment_status !== PaymentStatus::Paid) {
                throw ValidationException::withMessages([
                    'order' => ['This order is not eligible for return.'],
                ]);
            }

            $item = $order->orderItems()
                ->whereKey($itemId)
                ->lockForUpdate()
                ->firstOrFail();

            $remainingQuantity = $item->quantity - $item->returned_quantity;

            if ($quantity < 1 || $quantity > $remainingQuantity) {
                throw ValidationException::withMessages([
                    'quantity' => ['Invalid return quantity.'],
                ]);
            }

            $book = Book::withTrashed()
                ->whereKey($item->book_id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($book->available_quantity + $quantity > $book->total_quantity) {
                throw ValidationException::withMessages([
                    'quantity' => ['Return would exceed total stock.'],
                ]);
            }

            $item->returned_quantity += $quantity;
            $item->save();

            $book->available_quantity += $quantity;
            $book->save();

            $hasRemainingBooks = $order->orderItems()
                ->whereColumn('returned_quantity', '<', 'quantity')
                ->exists();

            if (! $hasRemainingBooks) {
                $order->status = OrderStatus::Returned;
                $order->save();
            }

            return $order->load([
                'orderItems.book',
                'user:id,name,phone',
            ]);
        }, 3);
    }
}
