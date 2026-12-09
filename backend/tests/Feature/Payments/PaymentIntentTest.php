<?php

namespace Tests\Feature\Payments;

use App\Models\User;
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

    public function test_guest_cannot_create_payment_intent(): void
    {
        $this->postJson('/api/payments/intent', [
            'amount' => 1000,
            'orderId' => 1,
        ])->assertStatus(401);
    }

    public function test_authenticated_user_can_create_payment_intent(): void
    {
        Sanctum::actingAs($this->createUser());

        $this->postJson('/api/payments/intent', [
            'amount' => 1000,
            'orderId' => 1,
        ])
            ->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.client_secret', 'pi_fake_1_secret_test');
    }

    public function test_it_rejects_amount_below_minimum(): void
    {
        Sanctum::actingAs($this->createUser());

        $this->postJson('/api/payments/intent', [
            'amount' => 10,
            'orderId' => 1,
        ])
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['amount']]]);
    }
}
