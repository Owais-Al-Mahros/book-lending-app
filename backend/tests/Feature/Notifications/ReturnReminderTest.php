<?php

namespace Tests\Feature\Notifications;

use App\Models\Book;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Tests\TestCase;

class ReturnReminderTest extends TestCase
{
    use RefreshDatabase;

    private User $borrower;
    private Book $book;

    protected function setUp(): void
    {
        parent::setUp();

        $this->borrower = User::forceCreate([
            'name' => 'Borrower',
            'phone' => '0911111111',
            'password' => '12345678',
        ]);

        $this->book = Book::forceCreate([
            'title' => 'Book A',
            'author' => 'Author',
            'price' => 10,
            'number_of_pages' => 100,
            'total_quantity' => 50,
            'available_quantity' => 50,
            'description' => 'Test',
        ]);
    }

    private function createItem(string $status, int $daysFromToday, int $returned = 0): void
    {
        $order = Order::forceCreate([
            'user_id' => $this->borrower->id,
            'status' => $status,
            'delivery_address' => 'Test address',
            'payment_idempotency_key' => (string) Str::uuid(),
            'payment_expires_at' => now()->addDay(),
        ]);

        OrderItem::forceCreate([
            'order_id' => $order->id,
            'book_id' => $this->book->id,
            'quantity' => 2,
            'returned_quantity' => $returned,
            'borrowing_days' => 7,
            'price' => 10,
            'return_date' => today()->addDays($daysFromToday),
        ]);
    }

    public function test_it_sends_reminders_once_to_the_right_items(): void
    {
        $this->createItem('sent', 3);                  // يُرسَل (3 أيام)
        $this->createItem('received', 1);              // يُرسَل (يوم)
        $this->createItem('sent', 2);                  // لا: يومان ليسا ضمن 0 و1 و3
        $this->createItem('cancelled', 1);             // لا: الطلب ملغى
        $this->createItem('sent', 1, returned: 2);     // لا: أُرجع كله

        $this->artisan('reminders:send-returns')->assertSuccessful();

        $this->assertCount(2, $this->borrower->notifications()->get());

        // تشغيل ثانٍ: لا تكرار
        $this->artisan('reminders:send-returns')->assertSuccessful();

        $this->assertSame(2, $this->borrower->notifications()->count());

        $days = $this->borrower->notifications()->get()
            ->pluck('data.days_left')
            ->sort()
            ->values()
            ->all();

        $this->assertSame([1, 3], $days);
    }
}
