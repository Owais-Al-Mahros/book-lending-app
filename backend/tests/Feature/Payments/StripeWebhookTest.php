<?php

namespace Tests\Feature\Payments;

use App\Models\Book;
use App\Models\Order;
use App\Models\StripeEvent;
use App\Models\User;
use App\Services\OrderService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class StripeWebhookTest extends TestCase
{
    use RefreshDatabase;

    private function createOrder(): Order
    {
        $user = User::create([
            'name' => 'Test User',
            'phone' => '0911111111',
            'password' => '12345678',
        ]);

        $book = new Book;
        $book->title = 'Test Book';
        $book->author = 'Test Author';
        $book->price = '2.00';
        $book->number_of_pages = 100;
        $book->total_quantity = 5;
        $book->available_quantity = 5;
        $book->description = 'Test description';
        $book->save();

        $order = app(OrderService::class)->createOrder($user, [
            'delivery_address' => 'Damascus, Syria',
            'items' => [
                [
                    'book_id' => $book->id,
                    'quantity' => 1,
                    'borrowing_days' => 5,
                    'expected_price' => '10.00',
                ],
            ],
        ]);

        $order->stripe_payment_intent_id = "pi_test_{$order->id}";
        $order->save();

        return $order;
    }

    private function payload(string $eventId = 'evt_test_1', int $orderId = 1): string
    {
        return json_encode([
            'id' => $eventId,
            'object' => 'event',
            'type' => 'payment_intent.succeeded',
            'data' => [
                'object' => [
                    'id' => "pi_test_{$orderId}",
                    'object' => 'payment_intent',
                    'metadata' => [
                        'order_id' => (string) $orderId,
                    ],
                    'amount_received' => 1000,
                    'currency' => 'usd',
                ],
            ],
        ]);
    }

    private function sign(string $payload): string
    {
        $timestamp = time();
        $signature = hash_hmac(
            'sha256',
            $timestamp.'.'.$payload,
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
        $order = $this->createOrder();

        $payload = $this->payload('evt_test_1', $order->id);

        $this->sendWebhook($payload, $this->sign($payload))
            ->assertOk()
            ->assertJsonPath('success', true);

        $this->assertSame(1, StripeEvent::count());

        $this->assertDatabaseHas('orders', [
            'id' => $order->id,
            'status' => 'preparing',
            'payment_status' => 'paid',
        ]);
    }

    public function test_it_processes_same_event_only_once(): void
    {
        $order = $this->createOrder();

        $payload = $this->payload('evt_duplicate', $order->id);

        $this->sendWebhook($payload, $this->sign($payload))
            ->assertOk();

        $this->sendWebhook($payload, $this->sign($payload))
            ->assertOk();

        $this->assertSame(
            1,
            StripeEvent::where('event_id', 'evt_duplicate')->count()
        );

        $this->assertDatabaseHas('orders', [
            'id' => $order->id,
            'status' => 'preparing',
            'payment_status' => 'paid',
        ]);
    }
}
