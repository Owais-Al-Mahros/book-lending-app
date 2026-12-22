<?php

namespace App\Services;

use App\Enums\OrderStatus;
use App\Exceptions\DuplicateBookException;
use App\Exceptions\PotentialDuplicateBookException;
use App\Models\Book;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Http\UploadedFile;
use Illuminate\Pagination\LengthAwarePaginator;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Storage;
use Illuminate\Validation\ValidationException;
use RuntimeException;
use Throwable;

class BookService
{
    public function create(array $data, ?UploadedFile $coverImage = null): Book
    {
        $isbn = $data['isbn'] ?? null;

        $confirmDifferentEdition =
            (bool) ($data['confirm_different_edition'] ?? false);

        $this->ensureUniqueIsbn($isbn);

        $this->ensureNoPotentialDuplicate(
            $data['title'],
            $data['author'],
            $isbn,
            $confirmDifferentEdition
        );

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

        return $book->load('categories')->loadSum('reservedOrderItems as reserved_quantity',
            'quantity');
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

    private function ensureUniqueIsbn(?string $isbn, ?int $excludeBookId = null): void
    {
        if ($isbn === null) {
            return;
        }

        $query = Book::withTrashed()
            ->with('categories')
            ->where('isbn', $isbn);

        if ($excludeBookId !== null) {
            $query->where('id', '!=', $excludeBookId);
        }

        $existingBook = $query->first();

        if ($existingBook !== null) {
            throw new DuplicateBookException($existingBook);
        }
    }

    private function ensureNoPotentialDuplicate(string $title, string $author,
        ?string $isbn, bool $confirmDifferentEdition, ?int $excludeBookId = null): void
    {
        if ($confirmDifferentEdition) {
            return;
        }

        $query = Book::with('categories')
            ->where('title', $title)
            ->where('author', $author);

        if ($isbn !== null) {
            $query->whereNull('isbn');
        }

        if ($excludeBookId !== null) {
            $query->where('id', '!=', $excludeBookId);
        }

        $similarBooks = $query->get();

        if ($similarBooks->isNotEmpty()) {
            throw new PotentialDuplicateBookException($similarBooks);
        }
    }

    public function update(Book $book, array $data, ?UploadedFile $coverImage = null): Book
    {
        $removeCover = (bool) ($data['remove_cover'] ?? false);

        $confirmDifferentEdition =
            (bool) ($data['confirm_different_edition'] ?? false);

        $categoryIds = $data['category_ids'] ?? null;

        unset(
            $data['category_ids'],
            $data['confirm_different_edition'],
            $data['remove_cover'],
            $data['cover_image']
        );

        $newCoverPath = null;
        $oldCoverPath = null;
        $isbn = null;

        try {
            if ($coverImage !== null) {
                $newCoverPath = $coverImage->store('covers', 'public');

                if ($newCoverPath === false) {
                    $newCoverPath = null;

                    throw new RuntimeException(
                        'Failed to store book cover.'
                    );
                }
            }

            $book = DB::transaction(function () use (
                $book,
                $data,
                $categoryIds,
                $confirmDifferentEdition,
                $removeCover,
                $newCoverPath,
                &$oldCoverPath,
                &$isbn
            ) {
                $book = Book::query()
                    ->lockForUpdate()
                    ->findOrFail($book->id);

                $title = $data['title'] ?? $book->title;
                $author = $data['author'] ?? $book->author;

                $isbn = array_key_exists('isbn', $data)
                    ? $data['isbn']
                    : $book->isbn;

                $identityChanged =
                    $title !== $book->title ||
                    $author !== $book->author ||
                    $isbn !== $book->isbn;

                if ($identityChanged) {
                    $this->ensureUniqueIsbn($isbn, $book->id);

                    $this->ensureNoPotentialDuplicate(
                        $title,
                        $author,
                        $isbn,
                        $confirmDifferentEdition,
                        $book->id
                    );
                }

                $book->fill($data);

                if ($removeCover || $newCoverPath !== null) {
                    $oldCoverPath = $book->cover_image;
                    $book->cover_image = $newCoverPath;
                }

                $book->save();

                if ($categoryIds !== null) {
                    $book->categories()->sync($categoryIds);
                }

                return $book;
            }, 3);

        } catch (UniqueConstraintViolationException $e) {
            $this->cleanupCover($newCoverPath);

            $this->ensureUniqueIsbn($isbn, $book->id);

            throw $e;
        } catch (Throwable $e) {
            $this->cleanupCover($newCoverPath);

            throw $e;
        }

        $this->cleanupCover($oldCoverPath);

        return $book->load('categories')->loadSum('reservedOrderItems as reserved_quantity',
            'quantity');
    }

    public function getBooks(array $categoryIds = [],
        int $perPage = 12, ?string $search = null, ?int $userId = null): LengthAwarePaginator
    {
        $query = Book::with('categories:id,name')
            ->withReservedQuantity()
            ->latest()
            ->orderByDesc('id');

        foreach ($categoryIds as $categoryId) {
            $query->whereHas('categories', function ($q) use ($categoryId) {
                $q->where('categories.id', $categoryId);
            });
        }

        $search = trim((string) $search);

        if ($search !== '') {
            $term = '%'.$search.'%';

            $query->where(function ($q) use ($term) {
                $q->where('title', 'like', $term)
                    ->orWhere('author', 'like', $term)
                    ->orWhereHas('categories', function ($c) use ($term) {
                        $c->where('name', 'like', $term);
                    });
            });
        }

        if ($userId !== null) {
            $query->withIsFavorite($userId);
        }

        return $query->paginate($perPage)->withQueryString();
    }

    public function increaseStock(Book $book, int $quantity): Book
    {
        $book = DB::transaction(function () use ($book, $quantity) {
            $book = Book::query()
                ->lockForUpdate()
                ->findOrFail($book->id);

            if ($book->total_quantity + $quantity > 4294967295) {
                throw ValidationException::withMessages([
                    'quantity' => [
                        'The resulting stock exceeds the maximum allowed quantity.',
                    ],
                ]);
            }

            $book->total_quantity += $quantity;
            $book->available_quantity += $quantity;

            $book->save();

            return $book;
        }, 3);

        return $book->load('categories')->loadSum('reservedOrderItems as reserved_quantity',
            'quantity');
    }

    public function delete(Book $book): void
    {
        DB::transaction(function () use ($book) {
            $book = Book::query()
                ->lockForUpdate()
                ->findOrFail($book->id);

            if ($book->available_quantity !== $book->total_quantity) {
                throw ValidationException::withMessages([
                    'book' => [
                        'This book has copies that have not been returned.',
                    ],
                ]);
            }

            $hasReservations = $book->orderItems()
                ->whereHas('order', function ($query) {
                    $query->whereIn('status', [
                        OrderStatus::PendingPayment,
                        OrderStatus::Preparing,
                    ]);
                })
                ->exists();

            if ($hasReservations) {
                throw ValidationException::withMessages([
                    'book' => [
                        'This book has active reservations.',
                    ],
                ]);
            }

            $book->delete();
        }, 3);
    }

    public function restore(Book $book): Book
    {
        $book = DB::transaction(function () use ($book) {
            $book = Book::withTrashed()
                ->lockForUpdate()
                ->findOrFail($book->id);

            if (! $book->trashed()) {
                throw ValidationException::withMessages([
                    'book' => ['This book is not deleted.'],
                ]);
            }

            $book->restore();

            return $book;
        }, 3);

        return $book->load('categories')->loadSum('reservedOrderItems as reserved_quantity',
            'quantity');
    }

    public function getDeletedBooks(int $perPage = 12): LengthAwarePaginator
    {
        return Book::onlyTrashed()
            ->with('categories')
            ->withReservedQuantity()
            ->latest('deleted_at')
            ->orderByDesc('id')
            ->paginate($perPage)
            ->withQueryString();
    }
}
