<?php

namespace Tests\Feature\Notifications;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\User;
use App\Notifications\NewOrderNotification;
use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Support\Str;
use Laravel\Sanctum\Sanctum;
use Tests\TestCase;

class NotificationApiTest extends TestCase
{
    use RefreshDatabase;

    private User $owner;
    private User $borrower;
    private Order $order;

    protected function setUp(): void
    {
        parent::setUp();

        $this->owner = User::forceCreate([
            'name' => 'Owner',
            'phone' => '0922222222',
            'password' => '12345678',
            'role' => 'owner',
        ]);

        $this->borrower = User::forceCreate([
            'name' => 'Borrower',
            'phone' => '0911111111',
            'password' => '12345678',
        ]);

        $this->order = Order::forceCreate([
            'user_id' => $this->borrower->id,
            'delivery_address' => 'Test address',
            'payment_idempotency_key' => (string) Str::uuid(),
            'payment_expires_at' => now()->addDay(),
        ]);
    }

    public function test_owner_is_notified_when_order_is_paid(): void
    {
        $this->order->payment_status = PaymentStatus::Paid;
        $this->order->save();

        $this->assertSame(1, $this->owner->notifications()->count());
        $this->assertSame('new_order', $this->owner->notifications()->first()->data['type']);
        $this->assertSame(0, $this->borrower->notifications()->count());
    }

    public function test_owner_is_not_notified_when_payment_status_is_unchanged(): void
    {
        $this->order->status = OrderStatus::Cancelled;
        $this->order->save();

        $this->assertSame(0, $this->owner->notifications()->count());
    }

    public function test_user_lists_own_notifications_with_unread_count(): void
    {
        $this->owner->notify(new NewOrderNotification($this->order));
        $this->owner->notify(new NewOrderNotification($this->order));

        Sanctum::actingAs($this->owner);

        $this->getJson('/api/notifications')
            ->assertStatus(200)
            ->assertJsonPath('data.unread_count', 2)
            ->assertJsonCount(2, 'data.notifications');
    }

    public function test_user_can_mark_notification_as_read(): void
    {
        $this->owner->notify(new NewOrderNotification($this->order));
        $notification = $this->owner->notifications()->first();

        Sanctum::actingAs($this->owner);

        $this->patchJson("/api/notifications/{$notification->id}/read")
            ->assertStatus(200);

        $this->assertNotNull($notification->fresh()->read_at);
    }

    public function test_user_cannot_read_another_users_notification(): void
    {
        $this->owner->notify(new NewOrderNotification($this->order));
        $notification = $this->owner->notifications()->first();

        Sanctum::actingAs($this->borrower);

        $this->patchJson("/api/notifications/{$notification->id}/read")
            ->assertStatus(404);

        $this->assertNull($notification->fresh()->read_at);
    }
}
