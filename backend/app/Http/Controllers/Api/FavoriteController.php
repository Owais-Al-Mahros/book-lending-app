<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Requests\IndexFavoriteRequest;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Services\FavoriteService;
use App\Support\ApiResponse;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;

class FavoriteController extends Controller
{
    public function index(IndexFavoriteRequest $request, FavoriteService $service): JsonResponse
    {
        $data = $request->validated();
        $perPage = $data['per_page'] ?? 12;
        $favorites = $service->getFavorites($request->user(), $perPage);
        $paginatedData = BookResource::collection($favorites)
            ->response()
            ->getData(true);

        return ApiResponse::success([
            'books' => $paginatedData['data'],
            'links' => $paginatedData['links'],
            'meta' => $paginatedData['meta'],
        ], 'Favorites retrieved successfully.');
    }

    public function store(Request $request, Book $book, FavoriteService $service): JsonResponse
    {
        $service->addFavorite($request->user(), $book);

        return ApiResponse::success(
            null,
            'Favorite added successfully.',
            200
        );
    }

    public function destroy(Request $request, Book $book, FavoriteService $service): JsonResponse
    {
        $service->removeFavorite($request->user(), $book);

        return ApiResponse::success(
            null,
            'Favorite removed successfully.',
            200
        );
    }
}
