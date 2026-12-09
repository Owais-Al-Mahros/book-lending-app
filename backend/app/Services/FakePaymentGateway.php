<?php

namespace App\Services;

use App\Contracts\PaymentGateway;

class FakePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId): string
    {
        return "pi_fake_{$orderId}_secret_test";
    }
}
