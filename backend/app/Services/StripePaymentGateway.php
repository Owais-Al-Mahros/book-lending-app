<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use Stripe\StripeClient;

class StripePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId): array
    {
        $stripe = new StripeClient(config('services.stripe.secret'));

        $intent = $stripe->paymentIntents->create([
            'amount' => $amount,
            'currency' => 'usd',
            'metadata' => ['order_id' => $orderId],
            'automatic_payment_methods' => ['enabled' => true],
        ]);

        // $intent will return from stripe => {
        //     id , status => {requires_payment_method,succeeded or canceled} , client_secret=> رمز خاص بعملية الدفع الحالية
        // }

        return [
            'success' => true,
            'message' => 'Payment intent created',
            'data' => [
                'client_secret' => $intent->client_secret,
            ],
        ];
    }
}
