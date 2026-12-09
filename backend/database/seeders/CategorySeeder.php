<?php

namespace Database\Seeders;

use App\Models\Category;
use Illuminate\Database\Seeder;

class CategorySeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        $categories = ['Fantasy', 'Romance', 'Mystery', 'Thriller',
            'Science Fiction', 'Horror', 'Adventure', 'History', 'Biography',
            'Psychology', 'Philosophy', 'Science', 'Technology', 'Self-Development', "Children's Books",
            'Fiction', 'Classics', 'Poetry'];

        foreach ($categories as $category) {
            Category::firstOrCreate([
                'name' => $category]);
        }

    }
}
