<?php

namespace App\Services;

use App\Contracts\PaymentGateway;

class FakePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId, string $idempotencyKey): array
    {
        return ['id' => "pi_fake_{$orderId}", 'client_secret' => "pi_fake_{$orderId}_secret_test"];
    }

    public function retrieveIntent(string $intentId): string
    {
        return $intentId.'_secret_test';
    }
}
