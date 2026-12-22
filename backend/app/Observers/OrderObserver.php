<?php

namespace App\Observers;

use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\User;
use App\Notifications\NewOrderNotification;
use Illuminate\Support\Facades\Notification;

class OrderObserver
{
    public bool $afterCommit = true;

    public function updated(Order $order): void
    {
        if (! $order->wasChanged('payment_status') || $order->payment_status !== PaymentStatus::Paid) {
            return;
        }

        try {
            $owners = User::where('role', 'owner')->get();   // المستخدمون أصحاب المكتبة

            Notification::send($owners, new NewOrderNotification($order));
        } catch (\Throwable $e) {
            report($e);
        }
    }
}
