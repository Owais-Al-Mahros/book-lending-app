<?php

namespace Tests\Feature\Books;

use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Facades\Http;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BookLookupTest extends TestCase
{
    use RefreshDatabase;

    private const ISBN = '9780306406157';

    private function actingAsOwner(): void
    {
        Sanctum::actingAs(User::forceCreate([
            'name' => 'Owner',
            'phone' => '0922222222',
            'password' => '12345678',
            'role' => 'owner',
        ]));
    }

    public function test_guest_cannot_lookup_book(): void
    {
        $this->getJson('/api/books/lookup/' . self::ISBN)
            ->assertStatus(401);
    }

    public function test_borrower_cannot_lookup_book(): void
    {
        Sanctum::actingAs(User::create([
            'name' => 'Borrower',
            'phone' => '0911111111',
            'password' => '12345678',
        ]));

        $this->getJson('/api/books/lookup/' . self::ISBN)
            ->assertStatus(403);
    }

    public function test_it_returns_book_data_from_open_library(): void
    {
        Category::forceCreate(['name' => 'Fantasy']);

        Http::fake([
            'openlibrary.org/api/books*' => Http::response([
                'ISBN:' . self::ISBN => [
                    'title' => 'Test Book',
                    'authors' => [['name' => 'Jane Author']],
                    'subjects' => [['name' => 'Fantasy'], ['name' => 'Unknown Subject']],
                    'cover' => ['large' => 'https://example.com/cover.jpg'],
                ],
            ], 200),
            'openlibrary.org/isbn/*' => Http::response([], 404),
        ]);

        $this->actingAsOwner();

        $this->getJson('/api/books/lookup/' . self::ISBN)
            ->assertOk()
            ->assertJsonPath('data.title', 'Test Book')
            ->assertJsonPath('data.author', 'Jane Author')
            ->assertJsonPath('data.cover_url', 'https://example.com/cover.jpg')
            ->assertJsonPath('data.description', null)
            ->assertJsonCount(1, 'data.suggested_categories')
            ->assertJsonPath('data.suggested_categories.0.name', 'Fantasy');
    }

    public function test_it_returns_404_when_book_is_not_found(): void
    {
        Http::fake([
            'openlibrary.org/api/books*' => Http::response([], 200),
        ]);

        $this->actingAsOwner();

        $this->getJson('/api/books/lookup/' . self::ISBN)
            ->assertStatus(404)
            ->assertJsonPath('success', false);
    }

    public function test_it_returns_503_when_open_library_fails(): void
    {
        Http::fake([
            'openlibrary.org/*' => Http::response('error', 500),
        ]);

        $this->actingAsOwner();

        $this->getJson('/api/books/lookup/' . self::ISBN)
            ->assertStatus(503)
            ->assertJsonPath('success', false);
    }

    public function test_it_rejects_invalid_isbn(): void
    {
        $this->actingAsOwner();

        $this->getJson('/api/books/lookup/123')
            ->assertStatus(422);
    }
}
