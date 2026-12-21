<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Services\PaymentService;
use Illuminate\Console\Command;

class ProcessPendingRefunds extends Command
{
    protected $signature = 'orders:process-refunds';

    protected $description = 'Process pending order refunds';

    public function handle(PaymentService $service): int
    {
        $failed = 0;

        $orders = Order::query()
            ->where('status', OrderStatus::Cancelled)
            ->where('payment_status', PaymentStatus::RefundPending)
            ->lazyById();

        foreach ($orders as $order) {
            try {
                $service->processRefund($order);
            } catch (\Exception $e) {
                report($e);
                $failed++;
            }
        }

        return $failed > 0
            ? self::FAILURE
            : self::SUCCESS;
    }
}
