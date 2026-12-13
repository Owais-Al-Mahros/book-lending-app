<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use App\Exceptions\PaymentFailedException;
use Stripe\Exception\ApiErrorException;
use Stripe\StripeClient;

class StripePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId, string $idempotencyKey): array
    {
        try {
            $stripe = new StripeClient(config('services.stripe.secret'));

            $intent = $stripe->paymentIntents->create([
                'amount' => $amount,
                'currency' => 'usd',
                'metadata' => ['order_id' => $orderId],
                'automatic_payment_methods' => ['enabled' => true],
            ], [
                'idempotency_key' => $idempotencyKey,
            ]);
        } catch (ApiErrorException $e) {
            report($e);

            throw new PaymentFailedException('Payment service is unavailable, please try again later.', 0, $e);
        }

        return ['id' => $intent->id, 'client_secret' => $intent->client_secret];
    }

    public function retrieveIntent(string $intentId): string
    {
        try {
            $stripe = new StripeClient(config('services.stripe.secret'));

            $intent = $stripe->paymentIntents->retrieve($intentId);

            return $intent->client_secret;
        } catch (ApiErrorException $e) {
            report($e);

            throw new PaymentFailedException(
                'Payment service is unavailable, please try again later.',
                0,
                $e
            );
        }
    }
}
