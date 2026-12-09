<?php

namespace Tests\Feature\Payments;

use App\Models\StripeEvent;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StripeWebhookTest extends TestCase
{
    use RefreshDatabase;

    private function payload(string $eventId = 'evt_test_1'): string
    {
        return json_encode([
            'id' => $eventId,
            'object' => 'event',
            'type' => 'payment_intent.succeeded',
            'data' => [
                'object' => [
                    'id' => 'pi_test_1',
                    'object' => 'payment_intent',
                    'metadata' => ['order_id' => '1'],
                ],
            ],
        ]);
    }

    private function sign(string $payload): string
    {
        $timestamp = time();
        $signature = hash_hmac(
            'sha256',
            $timestamp . '.' . $payload,
            config('services.stripe.webhook_secret')
        );

        return "t={$timestamp},v1={$signature}";
    }

    private function sendWebhook(string $payload, string $signature)
    {
        return $this->call(
            'POST',
            '/api/stripe/webhook',
            [],
            [],
            [],
            [
                'CONTENT_TYPE' => 'application/json',
                'HTTP_ACCEPT' => 'application/json',
                'HTTP_STRIPE_SIGNATURE' => $signature,
            ],
            $payload
        );
    }

    public function test_it_rejects_invalid_signature(): void
    {
        $this->sendWebhook($this->payload(), 't=123,v1=invalid')
            ->assertStatus(400)
            ->assertJsonPath('success', false);

        $this->assertSame(0, StripeEvent::count());
    }

    public function test_it_accepts_valid_signature(): void
    {
        $payload = $this->payload();

        $this->sendWebhook($payload, $this->sign($payload))
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertSame(1, StripeEvent::count());
    }

    public function test_it_processes_same_event_only_once(): void
    {
        $payload = $this->payload('evt_duplicate');

        $this->sendWebhook($payload, $this->sign($payload))->assertOk();
        $this->sendWebhook($payload, $this->sign($payload))->assertOk();

        $this->assertSame(1, StripeEvent::where('event_id', 'evt_duplicate')->count());
    }
}
