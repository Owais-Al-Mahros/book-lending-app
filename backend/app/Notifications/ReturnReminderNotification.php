<?php

namespace App\Notifications;

use App\Models\OrderItem;
use Illuminate\Notifications\Notification;

class ReturnReminderNotification extends Notification
{
    public function __construct(private OrderItem $item, private int $daysLeft) {}

    public function via(object $notifiable): array
    {
        return ['database'];
    }

    public function toArray(object $notifiable): array
    {
        return [
            'type' => 'return_reminder',
            'order_id' => $this->item->order_id,        // رقم الطلب من $this->item
            'order_item_id' => $this->item->id,
            'book_title' => $this->item->book->title,      // عنوان الكتاب عبر علاقة book
            'return_date' => $this->item->return_date->toDateString(),     // تاريخ الإرجاع كنص (تلميح: ->toDateString())
            'days_left' => $this->daysLeft,       // الأيام المتبقية
        ];
    }
}
