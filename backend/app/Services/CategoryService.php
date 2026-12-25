<?php

namespace App\Services;

use App\Models\Category;
use Illuminate\Support\Facades\DB;
use Illuminate\Validation\ValidationException;

class CategoryService
{
    public function create(array $data): Category
    {
        return Category::create($data);
    }

    public function update(Category $category, array $data): Category
    {
        $category->update($data);

        return $category;
    }

    public function delete(Category $category): void
    {
        DB::transaction(function () use ($category) {
            $category = Category::query()
                ->lockForUpdate()
                ->findOrFail($category->id);

            if ($category->books()->withTrashed()->exists()) {
                throw ValidationException::withMessages([
                    'category' => [
                        'This category cannot be deleted because it is associated with books.',
                    ],
                ]);
            }

            $category->delete();
        }, 3);
    }
}
