<?php

namespace Database\Seeders;

use App\Models\Book;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class OrderSeeder extends Seeder
{
    public function run(): void
    {
        if (Order::exists()) {
            return; // لا نكرر الطلبات إذا شغّلنا الـ seeder مرتين
        }

        $borrower = User::where('phone', '0900000000')->firstOrFail();
        $books = Book::orderBy('id')->get(); // ثلاثة كتب: $books[0] و$books[1] و$books[2]

        // داخل نافذة 30 يوماً، وتُحسب
        $this->makeOrder($borrower, $books[0], 'received', 'paid', 10, 3);   // A
        $this->makeOrder($borrower, $books[1], 'received', 'paid', 5, 2);    // B
        $this->makeOrder($borrower, $books[2], 'sent', 'paid', 4, 1);        // C: موعد إرجاعه بعد 3 أيام
        $this->makeOrder($borrower, $books[2], 'preparing', 'paid', 1, 4);   // D

        // لا تُحسب في المستعار
        $this->makeOrder($borrower, $books[1], 'cancelled', 'unpaid', 6, 10);        // E
        $this->makeOrder($borrower, $books[0], 'pending_payment', 'unpaid', 2, 10);  // F

        // خارج نافذة 30 يوماً
        $this->makeOrder($borrower, $books[1], 'received', 'paid', 45, 5);   // G
    }

    private function makeOrder(User $user, Book $book, string $status, string $payment, int $daysAgo, int $qty): void
    {
        $createdAt = now()->subDays($daysAgo);

        $order = Order::forceCreate([
            'user_id' => $user->id,
            'status' => $status,
            'payment_status' => $payment,
            'delivery_address' => 'Baghdad, Demo Street',
            'payment_idempotency_key' => (string) Str::uuid(),
            'payment_expires_at' => $createdAt->copy()->addDay(),
            'created_at' => $createdAt,
            'updated_at' => $createdAt,
        ]);

        OrderItem::forceCreate([
            'order_id' => $order->id,
            'book_id' => $book->id,
            'quantity' => $qty,
            'borrowing_days' => 7,
            'price' => $book->price,
            'return_date' => in_array($status, ['sent', 'received'])
                ? $createdAt->copy()->addDays(7)->toDateString()
                : null,
        ]);
    }
}
