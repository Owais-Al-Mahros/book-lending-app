<?php

namespace App\Policies;

use App\Enums\PaymentStatus;
use App\Models\Order;
use App\Models\User;

class OrderPolicy
{
    public function viewAny(User $user): bool
    {
        return in_array($user->role, ['owner', 'borrower'], true);
    }

    public function view(User $user, Order $order): bool
    {
        if ($user->role === 'owner') {
            return in_array($order->payment_status, [
                PaymentStatus::Paid,
                PaymentStatus::RefundPending,
                PaymentStatus::Refunded,
                PaymentStatus::RefundFailed,
            ], true);
        }

        if ($user->role === 'borrower') {
            return $user->id === $order->user_id;
        }

        return false;
    }

    public function create(User $user): bool
    {
        return $user->role === 'borrower';
    }

    public function update(User $user, Order $order): bool
    {
        return false;
    }

    public function delete(User $user, Order $order): bool
    {
        return false;
    }

    public function restore(User $user, Order $order): bool
    {
        return false;
    }

    public function forceDelete(User $user, Order $order): bool
    {
        return false;
    }

    public function pay(User $user, Order $order): bool
    {
        return $user->role === 'borrower' && $user->id === $order->user_id;
    }

    public function updateStatus(User $user, Order $order): bool
    {
        return $user->role === 'owner' && $order->payment_status === PaymentStatus::Paid;
    }

    public function returnBooks(User $user, Order $order): bool
    {
        return $user->role === 'owner' && $order->payment_status === PaymentStatus::Paid;
    }

    public function cancel(User $user, Order $order): bool
    {
        return $user->role === 'borrower'
            && $user->id === $order->user_id;
    }
}
