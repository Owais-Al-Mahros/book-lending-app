<?php

namespace App\Enums;

enum OrderStatus: string
{
    case PendingPayment = 'pending_payment';
    case Preparing = 'preparing';
    case Sent = 'sent';
    case Received = 'received';
    case Cancelled = 'cancelled';
    case Returned = 'returned';
}
