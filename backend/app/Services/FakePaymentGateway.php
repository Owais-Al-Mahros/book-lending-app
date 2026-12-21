<?php

namespace App\Services;

use App\Contracts\PaymentGateway;
use App\Exceptions\PaymentFailedException;
use Illuminate\Support\Facades\Cache;

class FakePaymentGateway implements PaymentGateway
{
    public function createIntent(int $amount, int $orderId, string $idempotencyKey): array
    {
        $intentId = 'pi_fake_'.$idempotencyKey;

        Cache::rememberForever(
            'fake_stripe:intent:'.$intentId,
            fn () => [
                'id' => $intentId,
                'status' => 'requires_payment_method',
                'amount' => $amount,
                'amount_received' => 0,
                'currency' => 'usd',
            ]
        );

        return [
            'id' => $intentId,
            'client_secret' => $intentId.'_secret_test',
        ];
    }

    public function retrieveIntent(string $intentId): string
    {
        $this->getIntentDetails($intentId);

        return $intentId.'_secret_test';
    }

    public function getIntentDetails(string $intentId): array
    {
        return Cache::get('fake_stripe:intent:'.$intentId)
            ?? throw new PaymentFailedException(
                'Payment intent not found.'
            );
    }

    public function cancelIntent(string $intentId): array
    {
        $intent = $this->getIntentDetails($intentId);

        if ($intent['status'] === 'succeeded') {
            throw new PaymentFailedException(
                'Cannot cancel a successful payment.'
            );
        }

        $intent['status'] = 'canceled';

        Cache::forever(
            'fake_stripe:intent:'.$intentId,
            $intent
        );

        return $intent;
    }

    public function simulateSuccessfulPayment(string $intentId): array
    {
        $intent = $this->getIntentDetails($intentId);

        if ($intent['status'] === 'canceled') {
            throw new PaymentFailedException(
                'Cannot complete a canceled payment.'
            );
        }

        $intent['status'] = 'succeeded';
        $intent['amount_received'] = $intent['amount'];

        Cache::forever(
            'fake_stripe:intent:'.$intentId,
            $intent
        );

        return $intent;
    }

    public function createRefund(string $intentId, string $idempotencyKey): array
    {
        $refundId = 're_fake_'.$idempotencyKey;

        $existingRefund = Cache::get(
            'fake_stripe:refund:'.$refundId
        );

        if ($existingRefund !== null) {
            return $existingRefund;
        }

        $intent = $this->getIntentDetails($intentId);

        if ($intent['status'] !== 'succeeded') {
            throw new PaymentFailedException(
                'Cannot refund an unsuccessful payment.'
            );
        }

        $existingRefund = $this->findRefundByIntent($intentId);

        if ($existingRefund !== null) {
            return $existingRefund;
        }

        $refund = [
            'id' => $refundId,
            'status' => 'succeeded',
            'amount' => $intent['amount_received'],
            'currency' => $intent['currency'],
            'payment_intent' => $intentId,
        ];

        Cache::forever(
            'fake_stripe:refund:'.$refundId,
            $refund
        );

        Cache::forever(
            'fake_stripe:refund_by_intent:'.$intentId,
            $refundId
        );

        return $refund;
    }

    public function getRefundDetails(string $refundId): array
    {
        return Cache::get('fake_stripe:refund:'.$refundId)
            ?? throw new PaymentFailedException(
                'Refund not found.'
            );
    }

    public function findRefundByIntent(string $intentId): ?array
    {
        $refundId = Cache::get(
            'fake_stripe:refund_by_intent:'.$intentId
        );

        if ($refundId === null) {
            return null;
        }

        return $this->getRefundDetails($refundId);
    }
}
