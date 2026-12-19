<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Services\PaymentService;
use Illuminate\Console\Command;

class ExpirePendingOrders extends Command
{
    protected $signature = 'orders:expire';

    protected $description = 'Cancel orders with expired payment deadlines';

    public function handle(PaymentService $paymentService): int
    {
        $expiredCount = 0;
        $failedCount = 0;

        $orders = Order::query()
            ->where('status', OrderStatus::PendingPayment)
            ->where('payment_status', PaymentStatus::Unpaid)
            ->where('payment_expires_at', '<=', now())
            ->lazyById();

        foreach ($orders as $order) {
            try {
                if ($paymentService->expirePayment($order)) {
                    $expiredCount++;
                }
            } catch (\Exception $e) {
                report($e);
                $failedCount++;
            }
        }

        $this->info("Expired orders cancelled: {$expiredCount}");
        $this->info("Failed operations: {$failedCount}");

        return $failedCount > 0
            ? self::FAILURE
            : self::SUCCESS;
    }
}
