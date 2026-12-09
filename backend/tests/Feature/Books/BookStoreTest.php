<?php

namespace Tests\Feature\Books;

use App\Models\Book;
use App\Models\Category;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class BookStoreTest extends TestCase
{
    use RefreshDatabase;

    private int $categoryId;

    protected function setUp(): void
    {
        parent::setUp();

        $this->categoryId = Category::forceCreate(['name' => 'Fantasy'])->id;
    }

    private function actingAsOwner(): void
    {
        Sanctum::actingAs(User::forceCreate([
            'name' => 'Owner',
            'phone' => '0922222222',
            'password' => '12345678',
            'role' => 'owner',
        ]));
    }

    private function validData(array $overrides = []): array
    {
        return array_merge([
            'title' => 'The Hobbit',
            'author' => 'J. R. R. Tolkien',
            'price' => 12.5,
            'total_quantity' => 4,
            'number_of_pages' => 200,
            'description' => 'A hobbit goes on an unexpected journey.',
            'category_ids' => [$this->categoryId],
        ], $overrides);
    }

    public function test_guest_cannot_add_book(): void
    {
        $this->postJson('/api/books', $this->validData())
            ->assertStatus(401);
    }

    public function test_borrower_cannot_add_book(): void
    {
        Sanctum::actingAs(User::create([
            'name' => 'Borrower',
            'phone' => '0911111111',
            'password' => '12345678',
        ]));

        $this->postJson('/api/books', $this->validData())
            ->assertStatus(403);
    }

    public function test_owner_can_add_book(): void
    {
        $this->actingAsOwner();

        $this->postJson('/api/books', $this->validData())
            ->assertStatus(201)
            ->assertJsonPath('success', true)
            ->assertJsonPath('data.title', 'The Hobbit')
            ->assertJsonPath('data.available_quantity', 4);

        $this->assertSame(1, Book::count());
    }

    public function test_it_requires_mandatory_fields(): void
    {
        $this->actingAsOwner();

        $this->postJson('/api/books', [])
            ->assertStatus(422)
            ->assertJsonStructure([
                'data' => ['errors' => ['title', 'author', 'price','number_of_pages', 'total_quantity', 'description', 'category_ids']],
            ]);
    }

    public function test_it_rejects_duplicate_isbn(): void
    {
        $this->actingAsOwner();

        $this->postJson('/api/books', $this->validData(['isbn' => '9780306406157']))
            ->assertStatus(201);

        $this->postJson('/api/books', $this->validData([
            'title' => 'Another Title',
            'isbn' => '9780306406157',
        ]))
            ->assertStatus(409)
            ->assertJsonPath('data.code', 'DUPLICATE_ISBN');

        $this->assertSame(1, Book::count());
    }

    public function test_it_warns_about_potential_duplicate_without_isbn(): void
    {
        $this->actingAsOwner();

        $this->postJson('/api/books', $this->validData())->assertStatus(201);

        $this->postJson('/api/books', $this->validData())
            ->assertStatus(409)
            ->assertJsonPath('data.code', 'POTENTIAL_DUPLICATE');

        $this->assertSame(1, Book::count());
    }
}
