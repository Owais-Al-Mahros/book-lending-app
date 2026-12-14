<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Exceptions\PaymentFailedException;
use App\Models\Order;
use App\Models\User;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Gate;
use Illuminate\Validation\ValidationException;

class PaymentService
{
    public function __construct(private PaymentGateway $paymentGateway,
        private OrderService $orderService) {}

    private function ensureOrderIsPayable(Order $order): void
    {
        if ($order->status !== OrderStatus::PendingPayment ||
        $order->payment_status !== PaymentStatus::Unpaid) {
            throw ValidationException::withMessages([
                'order' => ['This order is not eligible for payment.'],
            ]);
        }
        if ($order->payment_expires_at->lessThanOrEqualTo(now())) {
            throw ValidationException::withMessages([
                'order' => ['The payment deadline has expired.'],
            ]);
        }
    }

    private function calculatePaymentAmountInCents(Order $order): int
    {
        $total = $this->orderService->calculateOrderTotal($order);

        $this->orderService->ensureTotalIsPayable($total);

        return (int) bcmul($total, '100', 0);
    }

    public function createPaymentIntent(User $user, Order $order): string
    {
        Gate::forUser($user)->authorize('pay', $order);

        return DB::transaction(function () use ($order) {
            $order = Order::query()
                ->whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            $this->ensureOrderIsPayable($order);

            if ($order->stripe_payment_intent_id !== null) {
                return $this->paymentGateway->retrieveIntent(
                    $order->stripe_payment_intent_id
                );
            }

            $amount = $this->calculatePaymentAmountInCents($order);

            $intent = $this->paymentGateway->createIntent(
                $amount,
                $order->id,
                $order->payment_idempotency_key
            );

            $order->stripe_payment_intent_id = $intent['id'];
            $order->save();

            return $intent['client_secret'];
        });
    }

    private function hasPaymentExpired(Order $order): bool
    {
        return $order->status === OrderStatus::PendingPayment
            && $order->payment_status === PaymentStatus::Unpaid
            && $order->payment_expires_at->lessThanOrEqualTo(now());
    }

    private function reconcileExpiredIntent(Order $order, array $intent): bool
    {
        if ($intent['id'] !== $order->stripe_payment_intent_id) {
            throw new \RuntimeException('Payment intent mismatch.');
        }

        if ($intent['status'] === 'succeeded') {
            $this->orderService->markAsPaid(
                $order->id,
                $intent['id'],
                $intent['amount_received'],
                $intent['currency']
            );

            return false;
        }

        return $intent['status'] === 'canceled';
    }

    private function canCancelExpiredIntent(Order $order): bool
    {
        $intentId = $order->stripe_payment_intent_id;

        $intent = $this->paymentGateway->getIntentDetails($intentId);

        if (in_array($intent['status'], ['succeeded', 'canceled'], true)) {
            return $this->reconcileExpiredIntent($order, $intent);
        }

        try {
            $intent = $this->paymentGateway->cancelIntent($intentId);

        } catch (PaymentFailedException $e) {
            $intent = $this->paymentGateway->getIntentDetails($intentId);
        }

        return $this->reconcileExpiredIntent($order, $intent);
    }

    public function expirePayment(Order $order): bool
    {
        return DB::transaction(function () use ($order) {

            $order = Order::query()->whereKey($order->id)->lockForUpdate()->firstOrFail();

            if (! $this->hasPaymentExpired($order)) {
                return false;
            }

            if ($order->stripe_payment_intent_id !== null && ! $this->canCancelExpiredIntent($order)) {
                return false;
            }

            $order->status = OrderStatus::Cancelled;
            $order->cancellation_reason = 'Payment deadline expired.';
            $order->save();

            return true;
        });
    }
}
