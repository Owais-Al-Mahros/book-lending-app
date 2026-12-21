<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BookController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\StripeWebhookController;
use App\Http\Controllers\Api\ReportController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

Route::get('/ping', function () {
    return response()->json(['message' => 'pong']);
});

// Authentication
Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
Route::post('/reset-password', [AuthController::class, 'resetPassword']);

// Stripe webhook: no token, protected by Stripe signature
Route::post('/stripe/webhook', [StripeWebhookController::class, 'handle']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::patch('/addEmail', [AuthController::class, 'addEmail']);

    // payment apis
    Route::post('/payments/intent', [PaymentController::class, 'createIntent']);
});

// Public routes
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/books', [BookController::class, 'index']);
Route::get('/books/{book}', [BookController::class, 'show']);
// Owner routes
Route::middleware(['auth:sanctum', 'role:owner'])->group(function () {

    Route::get('/books/lookup/{isbn}', [BookController::class, 'lookup']);

    Route::post('/books', [BookController::class, 'store']);

    Route::get('/reports/top-books', [ReportController::class, 'topBooks']);
    Route::get('/reports/activity', [ReportController::class, 'activity']);
});
// orders
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/orders', [OrderController::class, 'index']);
    Route::get('/orders/{order}', [OrderController::class, 'show']);
    Route::post('/orders', [OrderController::class, 'store']);
    Route::patch('/orders/{order}/status', [OrderController::class, 'updateStatus']);
    Route::patch(
        '/orders/{order}/items/{item}/return',
        [OrderController::class, 'returnBooks']
    )->whereNumber('item');
});
