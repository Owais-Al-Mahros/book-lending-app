<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BookController;
use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\FavoriteController;
use App\Http\Controllers\Api\OrderController;
use App\Http\Controllers\Api\PaymentController;
use App\Http\Controllers\Api\ReportController;
use App\Http\Controllers\Api\StripeWebhookController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\NotificationController;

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

    // Payment APIs
    Route::post('/payments/intent', [PaymentController::class, 'createIntent']);
});

// Owner routes
Route::middleware(['auth:sanctum', 'role:owner'])->group(function () {
    Route::get('/books/lookup/{isbn}', [BookController::class, 'lookup']);

    Route::get('/books/deleted', [BookController::class, 'deletedBooks']);

    Route::post('/books', [BookController::class, 'store']);

    Route::patch('/books/{book}', [BookController::class, 'update']);

    Route::patch('/books/{book}/stock', [BookController::class, 'increaseStock']);

    Route::delete('/books/{book}', [BookController::class, 'destroy']);

    Route::patch('/books/{book}/restore', [BookController::class, 'restore'])->withTrashed();

    // Reports
    Route::get('/reports/top-books', [ReportController::class, 'topBooks']);
    Route::get('/reports/activity', [ReportController::class, 'activity']);
    Route::get('/reports/summary', [ReportController::class, 'summary']);

    // Category management
    Route::post('/categories', [CategoryController::class, 'store']);

    Route::patch('/categories/{category}', [CategoryController::class, 'update']);

    Route::delete('/categories/{category}', [CategoryController::class, 'destroy']);
});

// Public routes
Route::get('/categories', [CategoryController::class, 'index']);
Route::get('/books', [BookController::class, 'index']);
Route::get('/books/{book}', [BookController::class, 'show']);

// Orders
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/orders', [OrderController::class, 'index']);
    Route::get('/orders/{order}', [OrderController::class, 'show']);
    Route::post('/orders', [OrderController::class, 'store']);
    Route::patch('/orders/{order}/status', [OrderController::class, 'updateStatus']);

    Route::patch(
        '/orders/{order}/items/{item}/return',
        [OrderController::class, 'returnBooks']
    )->whereNumber('item');

    Route::patch('/orders/{order}/cancel', [OrderController::class, 'cancel']);

    // notiftcations
    Route::get("/notifications", [NotificationController::class, "index"]);
    Route::patch("/notifications/{id}/read", [NotificationController::class, "markAsRead"]);
});

Route::middleware(['auth:sanctum', 'role:borrower'])->group(function () {
    Route::get('/favorites', [FavoriteController::class, 'index']);
    Route::post('/favorites/{book}', [FavoriteController::class, 'store']);
    Route::delete('/favorites/{book}', [FavoriteController::class, 'destroy'])->withTrashed();
});
