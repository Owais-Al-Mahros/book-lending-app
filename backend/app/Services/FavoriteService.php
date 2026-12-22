<?php

namespace App\Services;

use App\Models\Book;
use App\Models\User;
use Illuminate\Database\UniqueConstraintViolationException;
use Illuminate\Pagination\LengthAwarePaginator;

class FavoriteService
{
    public function getFavorites(User $user, int $perPage = 12): LengthAwarePaginator
    {
        $books = $user->favoriteBooks()
            ->with('categories:id,name')
            ->withReservedQuantity()
            ->orderByPivot('created_at', 'desc')
            ->orderByDesc('books.id')
            ->withIsFavorite($user->id);

        return $books->paginate($perPage)->withQueryString();
    }

    public function addFavorite(User $user, Book $book): void
    {
        try {
            $user->favoriteBooks()->syncWithoutDetaching([$book->id]);
        } catch (UniqueConstraintViolationException $e) {
            return;
        }
    }

    public function removeFavorite(User $user, Book $book): void
    {
        $user->favoriteBooks()->detach($book->id);
    }
}
