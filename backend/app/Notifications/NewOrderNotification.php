<?php

namespace App\Notifications;

use App\Models\Order;
use Illuminate\Notifications\Notification;

class NewOrderNotification extends Notification
{
    public function __construct(private Order $order) {}

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(object $notifiable): array
    {
        return [
            'type' => 'new_order',
            'order_id' => $this->order->id,          // رقم الطلب
            'borrower_name' => $this->order->user->name,     // اسم المستعير (من علاقة user)
            'items_count' => $this->order->orderItems()->count(),       // عدد العناصر (تلميح: $this->order->orderItems()->count())
        ];
    }
}
