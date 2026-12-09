<?php

namespace App\Contracts;

interface PaymentGateway
{
    public function createIntent(int $amount, int $orderId): string;
}
