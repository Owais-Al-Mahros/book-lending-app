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
use Illuminate\Support\Facades\Log;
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

    private function reconcileIntent(Order $order, array $intent): bool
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

    private function canCancelIntent(Order $order): bool
    {
        $intentId = $order->stripe_payment_intent_id;

        $intent = $this->paymentGateway->getIntentDetails($intentId);

        if (in_array($intent['status'], ['succeeded', 'canceled'], true)) {
            return $this->reconcileIntent($order, $intent);
        }

        try {
            $intent = $this->paymentGateway->cancelIntent($intentId);

        } catch (PaymentFailedException $e) {
            $intent = $this->paymentGateway->getIntentDetails($intentId);
        }

        return $this->reconcileIntent($order, $intent);
    }

    public function expirePayment(Order $order): bool
    {
        return DB::transaction(function () use ($order) {

            $order = Order::query()->whereKey($order->id)->lockForUpdate()->firstOrFail();

            if (! $this->hasPaymentExpired($order)) {
                return false;
            }

            if ($order->stripe_payment_intent_id !== null && ! $this->canCancelIntent($order)) {
                return false;
            }

            $order->status = OrderStatus::Cancelled;
            $order->cancellation_reason = 'Payment deadline expired.';
            $order->save();

            return true;
        });
    }

    public function cancelOrder(User $user, Order $order, string $reason): Order
    {
        Gate::forUser($user)->authorize('cancel', $order);

        $order = DB::transaction(function () use ($order, $reason) {

            $order = Order::query()
                ->whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if (! in_array($order->status, [
                OrderStatus::PendingPayment,
                OrderStatus::Preparing,
            ], true)) {
                throw ValidationException::withMessages([
                    'order' => ['This order cannot be cancelled.'],
                ]);
            }

            if ($order->status === OrderStatus::PendingPayment) {

                if ($order->stripe_payment_intent_id !== null) {

                    $canCancel = $this->canCancelIntent($order);

                    $order->refresh();

                    if (! $canCancel &&
                        $order->payment_status !== PaymentStatus::Paid) {
                        throw ValidationException::withMessages([
                            'order' => [
                                'Payment is being processed. Please try again later.',
                            ],
                        ]);
                    }
                }
            }

            if ($order->payment_status === PaymentStatus::Paid) {
                $order->payment_status = PaymentStatus::RefundPending;
            }

            $order->status = OrderStatus::Cancelled;
            $order->cancellation_reason = $reason;
            $order->save();

            return $order->load('orderItems.book');
        });
        if ($order->payment_status === PaymentStatus::RefundPending) {
            try {
                $order = $this->processRefund($order);
            } catch (PaymentFailedException $e) {
                report($e);
                $order->refresh();
            }
        }

        return $order->load('orderItems.book');
    }

    public function processRefund(Order $order): Order
    {
        return DB::transaction(function () use ($order) {

            $order = Order::query()
                ->whereKey($order->id)
                ->lockForUpdate()
                ->firstOrFail();

            if ($order->status !== OrderStatus::Cancelled ||
                $order->payment_status !== PaymentStatus::RefundPending) {
                return $order;
            }

            if ($order->stripe_payment_intent_id === null) {
                throw new \RuntimeException('Missing payment intent.');
            }

            if ($order->stripe_refund_id !== null) {
                $refund = $this->paymentGateway->getRefundDetails(
                    $order->stripe_refund_id
                );
            } else {
                $refund = $this->paymentGateway->findRefundByIntent(
                    $order->stripe_payment_intent_id
                );

                if ($refund === null) {
                    $refund = $this->paymentGateway->createRefund(
                        $order->stripe_payment_intent_id,
                        'refund_'.$order->payment_idempotency_key
                    );
                }
            }

            $this->applyRefundResult($order, $refund);

            return $order;
        });
    }

    private function applyRefundResult(Order $order, array $refund): void
    {
        if ($refund['payment_intent'] !== $order->stripe_payment_intent_id) {
            throw new \RuntimeException('Refund payment intent mismatch.');
        }

        if ($order->stripe_refund_id !== null &&
            $order->stripe_refund_id !== $refund['id']) {
            throw new \RuntimeException('Refund ID mismatch.');
        }

        $expectedAmount = $this->calculatePaymentAmountInCents($order);

        if ($refund['amount'] !== $expectedAmount ||
            $refund['currency'] !== 'usd') {
            throw new \RuntimeException('Refund amount or currency mismatch.');
        }

        $order->stripe_refund_id = $refund['id'];

        $order->payment_status = match ($refund['status']) {
            'succeeded' => PaymentStatus::Refunded,
            'failed', 'canceled' => PaymentStatus::RefundFailed,
            'pending', 'requires_action' => PaymentStatus::RefundPending,
            default => throw new \RuntimeException('Unknown refund status.'),
        };

        $order->save();

        if ($order->payment_status === PaymentStatus::RefundFailed) {
            Log::error('Order refund failed.', [
                'order_id' => $order->id,
                'payment_intent_id' => $order->stripe_payment_intent_id,
                'refund_id' => $order->stripe_refund_id,
                'refund_status' => $refund['status'],
            ]);
        }
    }

    public function syncRefund(string $intentId, string $refundId): void
    {
        DB::transaction(function () use ($intentId, $refundId) {
            $order = Order::query()
                ->where('stripe_payment_intent_id', $intentId)
                ->lockForUpdate()
                ->first();

            if ($order === null) {
                return;
            }

            if ($order->status !== OrderStatus::Cancelled ||
                $order->payment_status !== PaymentStatus::RefundPending) {
                return;
            }

            $refund = $this->paymentGateway->getRefundDetails($refundId);

            $this->applyRefundResult($order, $refund);
        });
    }
}
