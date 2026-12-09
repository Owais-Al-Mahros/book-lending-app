<?php

namespace Tests\Feature\Books;

use App\Models\Book;
use App\Models\Category;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class BookSearchTest extends TestCase
{
    use RefreshDatabase;

    private int $adventureId;

    protected function setUp(): void
    {
        parent::setUp();

        $fantasy = Category::forceCreate(['name' => 'Fantasy']);
        $adventure = Category::forceCreate(['name' => 'Adventure']);
        $technology = Category::forceCreate(['name' => 'Technology']);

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
            'total_quantity' => 3,
            'number_of_pages' => 200,
            'available_quantity' => 3,
            'description' => 'Test description',
        ]);

        $book->categories()->attach($categoryIds);

        return $book;
    }

    public function test_it_searches_by_book_title(): void
    {
        $this->getJson('/api/books?search=hobbit')
            ->assertOk()
            ->assertJsonCount(1, 'data.books')
            ->assertJsonPath('data.books.0.title', 'The Hobbit');
    }

    public function test_it_searches_by_category_name(): void
    {
        $this->getJson('/api/books?search=fantasy')
            ->assertOk()
            ->assertJsonCount(2, 'data.books');
    }

    public function test_it_searches_by_author(): void
    {
        $this->getJson('/api/books?search=martin')
            ->assertOk()
            ->assertJsonCount(1, 'data.books')
            ->assertJsonPath('data.books.0.title', 'Clean Code');
    }

    public function test_it_returns_empty_list_when_nothing_matches(): void
    {
        $this->getJson('/api/books?search=zzz')
            ->assertOk()
            ->assertJsonCount(0, 'data.books');
    }

    public function test_search_works_together_with_category_filter(): void
    {
        $this->getJson('/api/books?' . http_build_query([
            'search' => 'fantasy',
            'category_ids' => [$this->adventureId],
        ]))
            ->assertOk()
            ->assertJsonCount(1, 'data.books')
            ->assertJsonPath('data.books.0.title', 'The Hobbit');
    }

    public function test_it_shows_book_details(): void
    {
        $book = Book::where('title', 'The Hobbit')->first();

        $this->getJson('/api/books/' . $book->id)
            ->assertOk()
            ->assertJsonPath('data.title', 'The Hobbit')
            ->assertJsonCount(2, 'data.categories');
    }

    public function test_it_returns_404_for_missing_book(): void
    {
        $this->getJson('/api/books/999')
            ->assertStatus(404)
            ->assertJsonPath('success', false);
    }
}
