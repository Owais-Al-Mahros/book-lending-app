<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\DuplicateBookException;
use App\Exceptions\ExternalServiceException;
use App\Exceptions\PotentialDuplicateBookException;
use App\Http\Controllers\Controller;
use App\Http\Requests\IncreaseStockRequest;
use App\Http\Requests\IndexBookRequest;
use App\Http\Requests\LookupBookRequest;
use App\Http\Requests\StoreBookRequest;
use App\Http\Requests\UpdateBookRequest;
use App\Http\Resources\BookResource;
use App\Models\Book;
use App\Services\BookService;
use App\Services\OpenLibraryService;
use App\Support\ApiResponse;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Throwable;

class BookController extends Controller
{
    public function index(IndexBookRequest $request, BookService $service): JsonResponse
    {
        $validated = $request->validated();

        $perPage = $validated['per_page'] ?? 12;
        $categoryIds = $validated['category_ids'] ?? [];
        $search = $validated['search'] ?? null;
        $user = $request->user('sanctum');
        $userId = null;

        if ($user?->role === 'borrower') {
            $userId = $user->id;
        }

        $books = $service->getBooks($categoryIds, $perPage, $search, $userId);

        $paginatedData = BookResource::collection($books)
            ->response()
            ->getData(true);

        return ApiResponse::success([
            'books' => $paginatedData['data'],
            'links' => $paginatedData['links'],
            'meta' => $paginatedData['meta'],
        ], 'Books retrieved successfully.');
    }

    public function lookup(LookupBookRequest $request, OpenLibraryService $service): JsonResponse
    {
        $isbn = $request->validated('isbn');
        try {
            $book = $service->lookupByIsbn($isbn);
            if ($book === null) {
                return ApiResponse::error(
                    'Book not found. Please enter the details manually.',
                    404
                );
            }

            return ApiResponse::success(
                $book,
                'Book found successfully.'
            );
        } catch (ConnectionException|ExternalServiceException $e) {
            report($e);

            return ApiResponse::error(
                'External book service is unavailable. Please enter the details manually.',
                503
            );
        }
    }

    public function store(StoreBookRequest $request, BookService $service): JsonResponse
    {
        try {
            $book = $service->create(
                $request->validated(),
                $request->file('cover_image')
            );
        } catch (DuplicateBookException $e) {
            return ApiResponse::error(
                $e->getMessage(),
                409,
                [
                    'code' => 'DUPLICATE_ISBN',
                    'existing_book' => new BookResource($e->book),
                    'is_deleted' => $e->book->trashed(),
                ]
            );
        } catch (PotentialDuplicateBookException $e) {
            return ApiResponse::error(
                $e->getMessage(),
                409,
                [
                    'code' => 'POTENTIAL_DUPLICATE',
                    'similar_books' => BookResource::collection($e->books),
                ]
            );
        } catch (Throwable $e) {
            report($e);

            return ApiResponse::error('Failed to create book.', 500);
        }

        return ApiResponse::success(
            new BookResource($book),
            'Book created successfully.',
            201
        );
    }

    public function show(Request $request, Book $book): JsonResponse
    {
        $book->load('categories:id,name');

        $book->loadSum(
            'reservedOrderItems as reserved_quantity',
            'quantity'
        );

        $user = $request->user('sanctum');

        if ($user?->role === 'borrower') {
            $book->loadExists([
                'favoritedByUsers as is_favorite' => function ($query) use ($user) {
                    $query->where('users.id', $user->id);
                },
            ]);
        }

        return ApiResponse::success(
            new BookResource($book),
            'Book retrieved successfully.'
        );
    }

    public function update(UpdateBookRequest $request, Book $book, BookService $service): JsonResponse
    {
        try {
            $book = $service->update(
                $book,
                $request->validated(),
                $request->file('cover_image')
            );
        } catch (DuplicateBookException $e) {
            return ApiResponse::error(
                $e->getMessage(),
                409,
                [
                    'code' => 'DUPLICATE_ISBN',
                    'existing_book' => new BookResource($e->book),
                    'is_deleted' => $e->book->trashed(),
                ]
            );
        } catch (PotentialDuplicateBookException $e) {
            return ApiResponse::error(
                $e->getMessage(),
                409,
                [
                    'code' => 'POTENTIAL_DUPLICATE',
                    'similar_books' => BookResource::collection($e->books),
                ]
            );
        } catch (Throwable $e) {
            report($e);

            return ApiResponse::error('Failed to update book.', 500);
        }

        return ApiResponse::success(
            new BookResource($book),
            'Book updated successfully.'
        );
    }

    public function increaseStock(IncreaseStockRequest $request, Book $book, BookService $service): JsonResponse
    {
        $book = $service->increaseStock(
            $book,
            (int) $request->validated('quantity')
        );

        return ApiResponse::success(
            new BookResource($book),
            'Book stock increased successfully.'
        );
    }

    public function destroy(Book $book, BookService $service): JsonResponse
    {
        $service->delete($book);

        return ApiResponse::success(
            null,
            'Book deleted successfully.'
        );
    }

    public function restore(Book $book, BookService $service): JsonResponse
    {
        $book = $service->restore($book);

        return ApiResponse::success(
            new BookResource($book),
            'Book restored successfully.'
        );
    }

    public function deletedBooks(Request $request, BookService $service): JsonResponse
    {
        $validated = $request->validate([
            'per_page' => 'sometimes|integer|min:1|max:50',
            'page' => 'sometimes|integer|min:1',
        ]);

        $books = $service->getDeletedBooks(
            $validated['per_page'] ?? 12
        );

        $response = BookResource::collection($books)
            ->response()
            ->getData(true);

        return ApiResponse::success([
            'books' => $response['data'],
            'links' => $response['links'],
            'meta' => $response['meta'],
        ], 'Deleted books retrieved successfully.');
    }
}
