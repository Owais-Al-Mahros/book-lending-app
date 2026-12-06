<?php

namespace App\Services;

use App\Contracts\PaymentGateway;

class FakePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId): array
    {

        return [
            'success' => true,
            'message' => 'Payment intent created',
            'data' => [
                'client_secret' => $orderId . $amount,
            ],
        ];
    }
}
