<?php

namespace App\Contracts;

interface PaymentGateway
{
    public function createIntent(int $amount, int $orderId, string $idempotencyKey): array; // خليتو يرجعلي ال id كمان

    public function retrieveIntent(string $intentId): string;

    public function getIntentDetails(string $intentId): array;

    public function cancelIntent(string $intentId): array;
}
