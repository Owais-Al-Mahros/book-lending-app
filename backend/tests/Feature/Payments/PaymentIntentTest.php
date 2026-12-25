<?php

namespace Tests\Feature\Payments;

use App\Models\Book;
use App\Models\Order;
use App\Models\User;
use App\Services\OrderService;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class PaymentIntentTest extends TestCase
{
    use RefreshDatabase;

    private function createUser(): User
    {
        return User::create([
            'name' => 'Test User',
            'phone' => '0911111111',
            'password' => '12345678',
        ]);
    }

    private function createOrder(User $user): Order
    {
        $book = new Book;
        $book->title = 'Test Book';
        $book->author = 'Test Author';
        $book->price = '2.00';
        $book->number_of_pages = 100;
        $book->total_quantity = 5;
        $book->available_quantity = 5;
        $book->description = 'Test description';
        $book->save();

        return app(OrderService::class)->createOrder($user, [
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
    }

    public function test_guest_cannot_create_payment_intent(): void
    {
        $this->postJson('/api/payments/intent', [
            'orderId' => 1,
        ])->assertStatus(401);
    }

    public function test_authenticated_user_can_create_payment_intent(): void
    {
        $user = $this->createUser();
        $order = $this->createOrder($user);

        Sanctum::actingAs($user);

        $this->postJson('/api/payments/intent', [
            'orderId' => $order->id,
        ])
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonPath(
                'data.client_secret',
                "pi_fake_{$order->payment_idempotency_key}_secret_test"
            );

        $this->assertDatabaseHas('orders', [
            'id' => $order->id,
            'stripe_payment_intent_id' => "pi_fake_{$order->payment_idempotency_key}",
            'status' => 'pending_payment',
            'payment_status' => 'unpaid',
        ]);
    }

    public function test_it_rejects_expired_payment_deadline(): void
    {
        $user = $this->createUser();
        $order = $this->createOrder($user);

        $order->payment_expires_at = now()->subMinute();
        $order->save();

        Sanctum::actingAs($user);

        $this->postJson('/api/payments/intent', [
            'orderId' => $order->id,
        ])
            ->assertStatus(422)
            ->assertJsonPath(
                'data.errors.order.0',
                'The payment deadline has expired.'
            );
    }
}
