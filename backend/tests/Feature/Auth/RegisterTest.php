<?php

namespace Tests\Feature\Auth;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class RegisterTest extends TestCase
{
    use RefreshDatabase;

    public function test_user_can_register_with_phone(): void
    {
        $this->postJson('/api/register', [
            'name' => 'New User',
            'phone' => '0933333333',
            'password' => '12345678',
        ])
            ->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.user.role', 'borrower')
            ->assertJsonStructure([
                'data' => [
                    'user' => ['id', 'name', 'email', 'phone', 'role'],
                    'token',
                ],
            ]);

        $this->assertDatabaseHas('users', ['phone' => '0933333333']);
    }

    public function test_it_rejects_duplicate_phone(): void
    {
        User::create([
            'name' => 'Existing',
            'phone' => '0933333333',
            'password' => '12345678',
        ]);

        $this->postJson('/api/register', [
            'name' => 'New User',
            'phone' => '0933333333',
            'password' => '12345678',
        ])
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['phone']]]);
    }

    public function test_it_rejects_short_password(): void
    {
        $this->postJson('/api/register', [
            'name' => 'New User',
            'phone' => '0933333333',
            'password' => '123',
        ])
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['password']]]);
    }

    public function test_it_requires_email_or_phone(): void
    {
        $this->postJson('/api/register', [
            'name' => 'New User',
            'password' => '12345678',
        ])
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['email', 'phone']]]);
    }
}
