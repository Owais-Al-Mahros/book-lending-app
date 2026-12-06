<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\BookController;
use App\Http\Controllers\Api\CategoryController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;

Route::get('/user', function (Request $request) {
    return $request->user();
})->middleware('auth:sanctum');

Route::get('/ping', function () {
    return response()->json(['message' => 'pong']);
});

// sin in , login
Route::post('/register', [AuthController::class, 'register']); // registing to the app
Route::post('/login', [AuthController::class, 'login']); // login to the app
Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']); // logout from the app
    Route::patch('/addEmail', [AuthController::class, 'addEmail']); //  add email to the app
});
// still working on it  (Owais)
Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);

// lockup for the book by the isbn (Raghad):
Route::get('/books/lookup/{isbn}', [BookController::class, 'lookup']);
// store new book (Raghad) :
Route::post('/books', [BookController::class, 'store']);
// get categories (raghad) :
Route::get('/categories', [CategoryController::class, 'index']);
// get books (raghad) :
Route::get('/books', [BookController::class, 'index']);
