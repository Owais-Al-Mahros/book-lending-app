<?php

namespace Tests\Feature\Reports;

use App\Models\Book;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\User;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class ReportsTest extends TestCase
{
    use RefreshDatabase;

    private User $borrower;
    private Book $bookA;
    private Book $bookB;

    protected function setUp(): void
    {
        parent::setUp();

        $this->borrower = User::forceCreate([
            'name' => 'Borrower',
            'phone' => '0911111111',
            'password' => '12345678',
        ]);
        Sanctum::actingAs(User::forceCreate([
            'name' => 'Owner',
            'phone' => '0922222222',
            'password' => '12345678',
            'role' => 'owner',
        ]));

        $this->bookA = $this->createBook('Book A');
        $this->bookB = $this->createBook('Book B');

        $this->createOrder('received', '2026-12-05 10:00:00', $this->bookA, 3);
        $this->createOrder('sent', '2026-12-10 10:00:00', $this->bookA, 2);
        $this->createOrder('preparing', '2026-12-12 10:00:00', $this->bookB, 4);
        $this->createOrder('cancelled', '2026-12-06 10:00:00', $this->bookB, 10);
        $this->createOrder('pending_payment', '2026-12-07 10:00:00', $this->bookA, 10);
        $this->createOrder('received', '2026-11-30 10:00:00', $this->bookA, 10);
    }

    private function createBook(string $title): Book
    {
        return Book::forceCreate([
            'title' => $title,
            'author' => 'Author',
            'price' => 10,
            'number_of_pages' => 100,
            'total_quantity' => 50,
            'available_quantity' => 50,
            'description' => 'Test',
        ]);
    }

    private function createOrder(string $status, string $createdAt, Book $book, int $quantity): void
    {
        $order = Order::forceCreate([
            'user_id' => $this->borrower->id,
            'status' => $status,
            'delivery_address' => 'Test address',
            'payment_idempotency_key' => (string) Str::uuid(),
            'payment_expires_at' => now()->addDay(),
            'created_at' => $createdAt,
            'updated_at' => $createdAt,
        ]);

        OrderItem::forceCreate([
            'order_id' => $order->id,
            'book_id' => $book->id,
            'quantity' => $quantity,
            'borrowing_days' => 7,
            'price' => 10,
        ]);
    }

    // اكتب أنت أول اختبار:
    // test_top_books_ranks_by_borrowed_quantity
    //   - GET /api/reports/top-books?from=2026-12-01&to=2026-12-31
    //   - assertStatus(200)
    //   - assertJsonCount(2, 'data')
    //   - assertJsonPath('data.0.title', 'Book A') و data.0.borrowed_quantity = 5 و data.0.orders_count = 2
    //   - assertJsonPath('data.1.title', 'Book B') و data.1.borrowed_quantity = 4

    public function  test_top_books_ranks_by_borrowed_quantity(): void
    {
        $response = $this->getJson("/api/reports/top-books?from=2026-12-01&to=2026-12-31");
        $response->assertStatus(200);
        $response->assertJsonCount(2, 'data');
        $response->assertJsonPath('data.0.title', 'Book A');
        $response->assertJsonPath('data.1.title', 'Book B');
        $response->assertJsonPath('data.0.borrowed_quantity', 5);
        $response->assertJsonPath('data.0.orders_count', 2);
        $response->assertJsonPath('data.1.borrowed_quantity', 4);
        $response->assertJsonPath('data.1.orders_count', 1);
    }

    public function test_activity_groups_borrowing_by_day(): void
    {
        $response = $this->getJson('/api/reports/activity?from=2026-12-01&to=2026-12-31');

        // 1) الحالة 200
        // 2) data.totals.orders = 3  و data.totals.books = 9
        // 3) عدد عناصر data.daily = 3   (تلميح: assertJsonCount(3, 'data.daily'))
        // 4) أول يوم: data.daily.0.date = '2026-12-05' و orders = 1 و books = 3
        // 5) آخر يوم: data.daily.2.date = '2026-12-12' و books = 4

        $response->assertStatus(200);
        $response->assertJsonPath('data.totals.orders', 3);
        $response->assertJsonPath('data.totals.books', 9);
        $response->assertJsonCount(3, 'data.daily');
        $response->assertJsonPath('data.daily.0.date', '2026-12-05');
        $response->assertJsonPath('data.daily.0.orders', 1);
        $response->assertJsonPath('data.daily.0.books', 3);
        $response->assertJsonPath('data.daily.2.date', '2026-12-12');
        $response->assertJsonPath('data.daily.2.books', 4);
    }
}
