<?php

namespace App\Services;

use App\Exceptions\InvalidWebhookSignatureException;
use App\Models\StripeEvent;
use Illuminate\Support\Facades\DB;
use Stripe\Webhook;

class StripeWebhookService
{
    public function __construct(private OrderService $orderService,
        private PaymentService $paymentService) {}

    public function process(string $payload, ?string $signature): void
    {
        try {
            $event = Webhook::constructEvent(
                $payload,
                $signature,
                config('services.stripe.webhook_secret')
            );
        } catch (\Throwable $e) {
            throw new InvalidWebhookSignatureException('Invalid signature', 0, $e);
        }
        DB::transaction(function () use ($event) {
            $record = StripeEvent::firstOrCreate(['event_id' => $event->id]);

            if (! $record->wasRecentlyCreated) {
                return;
            }

            if ($event->type === 'payment_intent.succeeded') {
                $this->handlePaymentSucceeded($event);
            } elseif (in_array($event->type, [
                'refund.created',
                'refund.updated',
                'refund.failed',
            ], true)) {
                $this->handleRefundEvent($event);
            }
        });
    }

    private function handlePaymentSucceeded($event): void
    {
        $intent = $event->data->object;

        $this->orderService->markAsPaid((int) $intent->metadata->order_id,
            $intent->id, $intent->amount_received, $intent->currency);
    }

    private function handleRefundEvent($event): void
    {
        $refund = $event->data->object;

        $this->paymentService->syncRefund(
            $refund->payment_intent,
            $refund->id
        );
    }
}
