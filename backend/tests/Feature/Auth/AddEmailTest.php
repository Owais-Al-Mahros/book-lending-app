<?php

namespace Tests\Feature\Auth;

use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class AddEmailTest extends TestCase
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

    public function test_guest_cannot_add_email(): void
    {
        $this->patchJson('/api/addEmail', ['email' => 'new@example.com'])
            ->assertStatus(401);
    }

    public function test_user_can_add_email(): void
    {
        Sanctum::actingAs($this->createUser());

        $this->patchJson('/api/addEmail', ['email' => 'new@example.com'])
            ->assertOk();

        $this->assertDatabaseHas('users', ['email' => 'new@example.com']);
    }

    public function test_it_rejects_email_used_by_another_user(): void
    {
        User::create([
            'name' => 'Other',
            'email' => 'taken@example.com',
            'phone' => '0922222222',
            'password' => '12345678',
        ]);

        Sanctum::actingAs($this->createUser());

        $this->patchJson('/api/addEmail', ['email' => 'taken@example.com'])
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['email']]]);
    }
}
