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
        User::firstOrCreate(
            ['phone' => '0922222222'],
            [
                'name' => 'owner',
                'email' => 'owner@gmail.com',
                'password' => '12345678',
                'role' => 'owner',
            ]
        );
        User::updateOrCreate(
            ['phone' => '0951845014'],
            [
                'name' => 'rslan',
                'email' => 'rslan123@gmail.com',
                'password' => '123456789',
                'role' => 'owner',
            ]
        );
        User::updateOrCreate(
            ['phone' => 'null'],
            [
                'name' => 'sidra',
                'email' => 'sidra123@gmail.com',
                'password' => '123456789',
                'role' => 'owner',
            ]
        );
    }
}
