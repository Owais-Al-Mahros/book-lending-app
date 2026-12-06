<?php

namespace Database\Seeders;

use Illuminate\Database\Console\Seeds\WithoutModelEvents;
use Illuminate\Database\Seeder;
use App\Models\User;

class UserSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        User::firstOrCreate(
            ['phone' => '0900000000'],          // الحقل الذي نبحث به
            [
                'name' => 'test',
                'email' => 'test@gmail.com',
                'password' => '12345678',     // كلمة تجريبية، تُشفَّر تلقائياً
            ]
        );
    }
}
