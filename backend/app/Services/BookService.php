<?php

namespace App\Services;

use App\Exceptions\DuplicateBookException;
use App\Exceptions\PotentialDuplicateBookException;
use App\Models\Book;
use Illuminate\Database\UniqueConstraintViolationException;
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
        $isbn = $data['isbn'] ?? null;

        if ($isbn !== null) {
            $existingBook = Book::withTrashed()
                ->with('categories')
                ->where('isbn', $isbn)
                ->first();

            if ($existingBook !== null) {
                throw new DuplicateBookException($existingBook);
            }
        }
        $confirmDifferentEdition = (bool) ($data['confirm_different_edition'] ?? false);

        if (! $confirmDifferentEdition) {
            $query = Book::with('categories')
                ->where('title', $data['title'])
                ->where('author', $data['author']);

            if ($isbn !== null) {
                $query->whereNull('isbn');
            }

            $similarBooks = $query->get();

            if ($similarBooks->isNotEmpty()) {
                throw new PotentialDuplicateBookException($similarBooks);
            }
        }

        $categoryIds = $data['category_ids'];

        unset($data['category_ids'], $data['confirm_different_edition']);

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
        } catch (UniqueConstraintViolationException $e) {
            $this->cleanupCover($coverPath);

            if ($isbn !== null) {
                $existingBook = Book::withTrashed()
                    ->with('categories')
                    ->where('isbn', $isbn)
                    ->first();

                if ($existingBook !== null) {
                    throw new DuplicateBookException($existingBook);
                }
            }

            throw $e;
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
                    'Failed to delete book cover: ' . $coverPath
                ));
            }
        } catch (Throwable $e) {
            report($e);
        }
    }

    public function getBooks(
        array $categoryIds = [],
        int $perPage = 12,
        ?string $search = null
    ): LengthAwarePaginator {
        $query = Book::with('categories:id,name')
            ->latest()
            ->orderByDesc('id');

        foreach ($categoryIds as $categoryId) {
            $query->whereHas('categories', function ($q) use ($categoryId) {
                $q->where('categories.id', $categoryId);
            });
        }

        $search = trim((string) $search);

        if ($search !== '') {
            $term = '%' . $search . '%';

            $query->where(function ($q) use ($term) {
                $q->where('title', 'like', $term)
                    ->orWhere('author', 'like', $term)
                    ->orWhereHas('categories', function ($c) use ($term) {
                        $c->where('name', 'like', $term);
                    });
            });
        }

        return $query->paginate($perPage)->withQueryString();
    }
}
