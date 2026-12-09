<?php

namespace Tests\Feature\Books;

use App\Models\Book;
use App\Models\Category;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BookFilterTest extends TestCase
{
    use RefreshDatabase;

    private int $fantasyId;

    private int $adventureId;

    protected function setUp(): void
    {
        parent::setUp();

        $fantasy = Category::forceCreate(['name' => 'Fantasy']);
        $adventure = Category::forceCreate(['name' => 'Adventure']);
        $technology = Category::forceCreate(['name' => 'Technology']);

        $this->fantasyId = $fantasy->id;
        $this->adventureId = $adventure->id;

        $this->createBook('Harry Potter', 'J. K. Rowling', [$fantasy->id]);
        $this->createBook('The Hobbit', 'J. R. R. Tolkien', [$fantasy->id, $adventure->id]);
        $this->createBook('Clean Code', 'Robert Martin', [$technology->id]);
    }

    private function createBook(string $title, string $author, array $categoryIds): Book
    {
        $book = Book::forceCreate([
            'title' => $title,
            'author' => $author,
            'price' => 10,
            'number_of_pages' => 200,
            'total_quantity' => 3,
            'available_quantity' => 3,
            'description' => 'Test description',
        ]);

        $book->categories()->attach($categoryIds);

        return $book;
    }

    public function test_it_filters_books_by_category(): void
    {
        $this->getJson('/api/books?' . http_build_query([
            'category_ids' => [$this->fantasyId],
        ]))
            ->assertOk()
            ->assertJsonCount(2, 'data.books');
    }

    public function test_it_requires_all_selected_categories(): void
    {
        $this->getJson('/api/books?' . http_build_query([
            'category_ids' => [$this->fantasyId, $this->adventureId],
        ]))
            ->assertOk()
            ->assertJsonCount(1, 'data.books')
            ->assertJsonPath('data.books.0.title', 'The Hobbit');
    }

    public function test_it_rejects_unknown_category(): void
    {
        $this->getJson('/api/books?' . http_build_query([
            'category_ids' => [9999],
        ]))
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['category_ids.0']]]);
    }

    public function test_it_rejects_per_page_above_limit(): void
    {
        $this->getJson('/api/books?per_page=100')
            ->assertStatus(422)
            ->assertJsonStructure(['data' => ['errors' => ['per_page']]]);
    }

    public function test_it_paginates_results(): void
    {
        $this->getJson('/api/books?per_page=2')
            ->assertOk()
            ->assertJsonCount(2, 'data.books')
            ->assertJsonPath('data.meta.total', 3)
            ->assertJsonPath('data.meta.last_page', 2);
    }

    public function test_deleted_books_are_hidden(): void
    {
        $book = Book::where('title', 'Clean Code')->first();
        $book->delete();

        $this->getJson('/api/books')
            ->assertOk()
            ->assertJsonCount(2, 'data.books');

        $this->getJson('/api/books/' . $book->id)
            ->assertStatus(404);
    }
}
