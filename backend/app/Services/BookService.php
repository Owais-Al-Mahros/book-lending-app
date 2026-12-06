<?php

namespace App\Services;

use App\Models\Book;
use Illuminate\Http\UploadedFile;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use RuntimeException;
use Throwable;

class BookService
{
    public function create(array $data, ?UploadedFile $coverImage = null): Book
    {
        $categoryIds = $data['category_ids'];

        unset($data['category_ids'], $data['use_external_cover']);

        $coverPath = null;
        try {
            if ($coverImage !== null) {
                $coverPath = $coverImage->store('covers', 'public');

                if ($coverPath === false) {
                    $coverPath = null;

                    throw new RuntimeException('Failed to store book cover.');
                }
            }

            $data['cover_image'] = $coverPath;

            $book = new Book($data);

            $book->available_quantity = $data['total_quantity'];

            DB::transaction(function () use ($book, $categoryIds) {
                $book->save();
                $book->categories()->attach($categoryIds);
            });
        } catch (Throwable $e) {
            $this->cleanupCover($coverPath);
            throw $e;
        }

        return $book->load('categories');
    }

    private function cleanupCover(?string $coverPath): void
    {
        if ($coverPath === null) {
            return;
        }

        try {
            if (! Storage::disk('public')->delete($coverPath)) {
                report(new RuntimeException(
                    'Failed to delete book cover: '.$coverPath
                ));
            }
        } catch (Throwable $e) {
            report($e);
        }
    }

    public function getBooks(
        array $categoryIds = [],
        int $perPage = 12
    ): LengthAwarePaginator {
        $query = Book::with('categories:id,name')
            ->latest()
            ->orderByDesc('id');

        foreach ($categoryIds as $categoryId) {
            $query->whereHas('categories', function ($q) use ($categoryId) {
                $q->where('categories.id', $categoryId);
            });
        }

        return $query->paginate($perPage)->withQueryString();
    }
}
