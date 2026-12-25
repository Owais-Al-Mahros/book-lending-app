<?php

namespace Database\Seeders;

use App\Models\Book;
use App\Models\Category;
use Illuminate\Database\Seeder;

class BookSeeder extends Seeder
{
    public function run(): void
    {
        $books = [
            [
                'title' => 'Harry Potter',
                'author' => 'J. K. Rowling',
                'price' => 1.50,
                'number_of_pages' => 320,
                'total_quantity' => 5,
                'description' => 'A young wizard discovers his magical heritage.',
                'categories' => ['Fantasy'],
            ],
            [
                'title' => 'Clean Code',
                'author' => 'Robert Martin',
                'price' => 2.00,
                'number_of_pages' => 200,
                'total_quantity' => 3,
                'description' => 'A handbook of agile software craftsmanship.',
                'categories' => ['Technology'],
            ],
            [
                'title' => 'The Hobbit',
                'author' => 'J. R. R. Tolkien',
                'price' => 1.00,
                'number_of_pages' => 215,
                'total_quantity' => 4,
                'description' => 'A hobbit goes on an unexpected journey.',
                'categories' => ['Fantasy', 'Adventure'],
            ],
        ];

        foreach ($books as $data) {
            $categoryNames = $data['categories'];
            unset($data['categories']);

            $book = Book::unguarded(function () use ($data) {
                return Book::firstOrCreate(
                    ['title' => $data['title'], 'author' => $data['author']],
                    $data + ['available_quantity' => $data['total_quantity']]
                );
            });

            $categoryIds = Category::whereIn('name', $categoryNames)->pluck('id');

            $book->categories()->syncWithoutDetaching($categoryIds);
        }
    }
}
