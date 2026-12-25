<?php

namespace App\Services;

use App\Models\Book;
use App\Enums\OrderStatus;
use App\Models\OrderItem;
use App\Models\User;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Database\Eloquent\Builder;
use App\Models\Order;
class ReportService
{
    private function borrowedItems(string $from, string $to): Builder
    {
        $start = Carbon::parse($from)->startOfDay();
        $end = Carbon::parse($to)->endOfDay();

        return OrderItem::query()
            ->join('orders', 'orders.id', '=', 'order_items.order_id')
            ->whereBetween('orders.created_at', [$start, $end])
            ->whereNotIn('orders.status', [OrderStatus::Cancelled->value, OrderStatus::PendingPayment->value]);
    }

    public function topBooks(string $from, string $to, int $limit = 10): Collection
    {
        $start = Carbon::parse($from)->startOfDay();
        $end = Carbon::parse($to)->endOfDay();

        return $this->borrowedItems($from, $to)
            ->join('books', 'books.id', '=', 'order_items.book_id')               // اربط books مع order_items.book_id
            ->selectRaw('books.id, books.title, books.author,
    SUM(order_items.quantity) as borrowed_quantity,
    COUNT(DISTINCT orders.id) as orders_count')
            ->groupBy('books.id', 'books.title', 'books.author')
            ->orderByDesc('borrowed_quantity')   // رتّب حسب borrowed_quantity
            ->limit($limit)         // المتغير الذي يصل للدالة
            ->get();
    }

    public function activity(string $from, string $to): array
    {
        $daily = $this->borrowedItems($from, $to)
            ->selectRaw('DATE(orders.created_at) as date,
            COUNT(DISTINCT orders.id) as orders,
            SUM(order_items.quantity) as books')
            ->groupByRaw('DATE(orders.created_at)')     // نفس تعبير DATE(orders.created_at)
            ->orderBy('date')        // رتّب حسب العمود date تصاعدياً
            ->get();

        return [
            'totals' => [
                'orders' => (int) $daily->sum('orders'),   // مجموع عمود orders
                'books' => (int) $daily->sum('books'),    // مجموع عمود books
            ],
            'daily' => $daily,
        ];
    }

    public function summary(): array
{
        $from = now()->subDays(30)->toDateString();
        $to   = now()->toDateString();
    return [
        'total_books' => Book::count(),
        'total_users' => User::where('role', 'borrower')->count(),
        'orders_by_status' => Order::query()
            ->whereNot('status', OrderStatus::PendingPayment->value)
            ->selectRaw('status, COUNT(*) as total')
            ->groupBy('status')
            ->pluck('total', 'status'),
        'top_books' => $this->topBooks($from,$to),
        'total_borrowed' => (int) $this->borrowedItems($from, $to)->sum('order_items.quantity')
           ];
    
}
}
