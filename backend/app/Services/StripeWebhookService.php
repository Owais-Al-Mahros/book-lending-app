<?php

namespace App\Services;

use App\Exceptions\InvalidWebhookSignatureException;
use App\Models\StripeEvent;
use Stripe\Webhook;

class StripeWebhookService
{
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

        $record = StripeEvent::firstOrCreate(['event_id' => $event->id]);

        if (! $record->wasRecentlyCreated) {
            return;
        }

        if ($event->type === 'payment_intent.succeeded') {
            $this->handlePaymentSucceeded($event);
        }
    }

    private function handlePaymentSucceeded($event): void
    {
        $orderId = (int) $event->data->object->metadata->order_id;

        // TODO: call OrderService::markAsPaid($orderId) once it exists
        logger("Order {$orderId} paid");
    }
}
