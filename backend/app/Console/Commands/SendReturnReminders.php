<?php

namespace App\Console\Commands;

use App\Enums\OrderStatus;
use Illuminate\Console\Command;
use App\Models\OrderItem;
use App\Notifications\ReturnReminderNotification;

class SendReturnReminders extends Command
{
    /**
     * The name and signature of the console command.
     *
     * @var string
     */
    protected $signature = 'reminders:send-returns';

    /**
     * The console command description.
     *
     * @var string
     */
    protected $description = 'Notify borrowers about books due soon';

    /**
     * Execute the console command.
     */
    public function handle(): int
    {
        $today = today();

        $items = OrderItem::query()
            ->with(['book', 'order.user'])
            ->whereBetween('return_date', [$today, $today->copy()->addDays(3)])        // اليوم + 3 أيام (تلميح: $today->copy()->addDays(3))
            ->whereColumn('returned_quantity', '<', 'quantity')      // العمود الذي نقارن به
            ->whereHas('order', fn($q) => $q->whereIn('status', [
                OrderStatus::Sent->value,
                OrderStatus::Received->value                                            // الحالة الثانية: received
            ]))
            ->get();

        $sent = 0;

        foreach ($items as $item) {
            $daysLeft = (int) $today->diffInDays($item->return_date);

            if (! in_array($daysLeft, [0, 1, 3], true)) {   // الأيام المسموحة: 3 و1 و0
                continue;
            }

            $user = $item->order->user;

            $alreadySent = $user->notifications()
                ->where('data->order_item_id', $item->id)
                ->where('data->days_left', $daysLeft)
                ->exists();

            if ($alreadySent) {
                continue;
            }

            $user->notify(new ReturnReminderNotification($item, $daysLeft));   // كلاس الإشعار الذي أنشأناه
            $sent++;
        }

        $this->info("Reminders sent: {$sent}");

        return self::SUCCESS;
    }
}
