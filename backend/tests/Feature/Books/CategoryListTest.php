<?php

namespace Tests\Feature\Books;

use App\Models\Category;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Tests\TestCase;

class CategoryListTest extends TestCase
{
    use RefreshDatabase;

    public function test_it_lists_categories_sorted_by_name(): void
    {
        Category::forceCreate(['name' => 'Fantasy']);
        Category::forceCreate(['name' => 'Adventure']);

        $this->getJson('/api/categories')
            ->assertOk()
            ->assertJsonPath('success', true)
            ->assertJsonCount(2, 'data')
            ->assertJsonPath('data.0.name', 'Adventure')
            ->assertJsonPath('data.1.name', 'Fantasy');
    }
}
