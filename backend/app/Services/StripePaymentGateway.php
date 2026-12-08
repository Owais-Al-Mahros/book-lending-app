<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use App\Exceptions\PaymentFailedException;
use Stripe\Exception\ApiErrorException;
use Stripe\StripeClient;

class StripePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId): string
    {
        try {
            $stripe = new StripeClient(config('services.stripe.secret'));

            $intent = $stripe->paymentIntents->create([
                'amount' => $amount,
                'currency' => 'usd',
                'metadata' => ['order_id' => $orderId],
                'automatic_payment_methods' => ['enabled' => true],
            ]);
        } catch (ApiErrorException $e) {
            report($e);

            throw new PaymentFailedException('Payment service is unavailable, please try again later.', 0, $e);
        }

        return $intent->client_secret;
    }
}
