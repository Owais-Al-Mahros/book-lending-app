<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\AddEmailRequest;
use App\Http\Requests\ForgotPasswordRequest;
use App\Http\Requests\LoginRequest;
use App\Http\Requests\RegisterRequest;
use App\Http\Requests\ResetPasswordRequest;
use App\Services\AuthService;
use App\Support\ApiResponse;
use Illuminate\Http\Request;
use App\Http\Resources\UserResource;
use App\Exceptions\InvalidResetCodeException;
use App\Exceptions\InvalidCredentialsException;

class AuthController extends Controller
{
    public function __construct(private AuthService $authService) {}

    public function register(RegisterRequest $request)
    {
        $result = $this->authService->register($request->validated());

        return ApiResponse::success([
            'user' => new UserResource($result['user']),
            'token' => $result['token'],
        ], "Welcome to book lending app {$result['user']->name}", 201);
    }

    public function login(LoginRequest $request)
    {
        try {
            $result = $this->authService->login($request->validated());
        } catch (InvalidCredentialsException $e) {
            return ApiResponse::error($e->getMessage(), 401, []);
        }

        return ApiResponse::success([
            'user' => new UserResource($result['user']),
            'token' => $result['token'],
        ], "welcome back {$result['user']->name}");
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return ApiResponse::success([], 'you logout your account');
    }

    public function addEmail(AddEmailRequest $request)
    {
        $user = $request->user();
        $user->update(['email' => $request->validated('email')]);

        return ApiResponse::success(['user' => new UserResource($user)], 'Email added successfully');
    }

    public function forgotPassword(ForgotPasswordRequest $request)
    {
        $this->authService->sendResetCode($request->validated('email'));

        return ApiResponse::success([], 'the code has been sent to your email');
    }

    public function resetPassword(ResetPasswordRequest $request)
    {
        try {
            $this->authService->resetPassword($request->validated());
        } catch (InvalidResetCodeException $e) {
            return ApiResponse::error($e->getMessage(), 422, []);
        }

        return ApiResponse::success([], 'Password reset successfully');
    }
}
