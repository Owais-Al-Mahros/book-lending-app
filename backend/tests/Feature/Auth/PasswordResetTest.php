<?php

namespace Tests\Feature\Auth;

use App\Mail\ResetCodeMail;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Tests\TestCase;

class PasswordResetTest extends TestCase
{
    use RefreshDatabase;

    private const EMAIL = 'user@example.com';

    private function createUser(): User
    {
        return User::create([
            'name' => 'Test User',
            'email' => self::EMAIL,
            'phone' => '0911111111',
            'password' => '12345678',
        ]);
    }

    private function storeResetCode(string $code, $createdAt = null): void
    {
        DB::table('password_reset_tokens')->insert([
            'email' => self::EMAIL,
            'token' => Hash::make($code),
            'created_at' => $createdAt ?? now(),
        ]);
    }

    public function test_it_sends_reset_code_by_mail(): void
    {
        Mail::fake();
        $this->createUser();

        $this->postJson('/api/forgot-password', ['email' => self::EMAIL])
            ->assertOk();

        Mail::assertSent(ResetCodeMail::class);
        $this->assertDatabaseHas('password_reset_tokens', ['email' => self::EMAIL]);
    }

    public function test_it_rejects_unknown_email(): void
    {
        Mail::fake();

        $this->postJson('/api/forgot-password', ['email' => 'nobody@example.com'])
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['email']]]);

        Mail::assertNothingSent();
    }

    public function test_it_resets_password_with_valid_code(): void
    {
        $this->createUser();
        $this->storeResetCode('123456');

        $this->postJson('/api/reset-password', [
            'email' => self::EMAIL,
            'code' => '123456',
            'password' => 'new-password-1',
        ])->assertOk();

        $this->postJson('/api/login', [
            'login' => self::EMAIL,
            'password' => 'new-password-1',
        ])->assertOk();

        $this->assertDatabaseMissing('password_reset_tokens', ['email' => self::EMAIL]);
    }

    public function test_it_rejects_wrong_code(): void
    {
        $this->createUser();
        $this->storeResetCode('123456');

        $this->postJson('/api/reset-password', [
            'email' => self::EMAIL,
            'code' => '000000',
            'password' => 'new-password-1',
        ])
            ->assertStatus(422)
            ->assertJsonPath('message', 'Invalid or expired code');
    }

    public function test_it_rejects_expired_code(): void
    {
        $this->createUser();
        $this->storeResetCode('123456', now()->subMinutes(11));

        $this->postJson('/api/reset-password', [
            'email' => self::EMAIL,
            'code' => '123456',
            'password' => 'new-password-1',
        ])
            ->assertStatus(422)
            ->assertJsonPath('message', 'Invalid or expired code');
    }
}
