<?php

namespace App\Services;

use App\Models\User;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\DB;
use App\Mail\ResetCodeMail;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Carbon;
use App\Exceptions\InvalidCredentialsException;
use App\Exceptions\InvalidResetCodeException;

class AuthService
{
    /**
     * Create a new class instance.
     */
    public function __construct()
    {
        //
    }

    public function register(array $data): array
    {
        $user = User::create($data);

        return [
            'user' => $user,
            'token' => $user->createToken('mobile')->plainTextToken,
        ];
    }

    public function login(array $data): array
    {
        $column = str_contains($data['login'], '@') ? 'email' : 'phone';
        $user = User::where($column, $data['login'])->first();

        if (! $user) {
            throw new InvalidCredentialsException('please create an account first then you can log in');
        }

        if (! Hash::check($data['password'], $user->password)) {
            throw new InvalidCredentialsException('please check your phone number or password');
        }

        return [
            'user' => $user,
            'token' => $user->createToken('mobile')->plainTextToken,
        ];
    }
    public function sendResetCode(string $email): void
    {
        $code = random_int(100000, 999999);

        DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $email],              // ابحث بهذا
            ['token' => Hash::make($code), 'created_at' => now()]  // وحدّث/أنشئ بهذه
        );

        Mail::to($email)->send(new ResetCodeMail((string) $code));
    }


    public function resetPassword(array $data): void
    {
        $record = DB::table('password_reset_tokens')->where('email', $data['email'])->first();

        $isValid = $record
            && ! Carbon::parse($record->created_at)->addMinutes(10)->isPast()
            && Hash::check($data['code'], $record->token);

        if (! $isValid) {
            throw new InvalidResetCodeException('Invalid or expired code');
        }

        $user = User::where('email', $data['email'])->first();
        $user->update(['password' => $data['password']]);

        DB::table('password_reset_tokens')->where('email', $data['email'])->delete();
    }
}
