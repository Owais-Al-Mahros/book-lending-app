<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\StripeEvent;

class StripeWebhookController extends Controller
{
    public function handle(Request $request)
    {
        $payload = $request->getContent();
        $sigHeader = $request->header('Stripe-Signature');

        try {
            $event = \Stripe\Webhook::constructEvent(
                $payload,
                $sigHeader,
                config('services.stripe.webhook_secret')
            );
        } catch (\Throwable $e) {
            return response()->json([
                "success" => false,
                "message" => "Invalid signature",
                "data" => []
            ], 400);
        }
        $record = StripeEvent::firstOrCreate(['event_id' => $event->id]);
        if (!$record->wasRecentlyCreated) {
            return response()->json([
                "success" => true,
                "message" => "Already processed",
                "data" => []
            ], 200);
        }
        if ($event->type == 'payment_intent.succeeded') {
            $orderId = $event->data->object->metadata->order_id;
            // استدعاء دالة تحويل الحالة ل true تم الدفع 
            logger("Order {$orderId} paid");
            // يمكن حذف السطر 32 بعد استدعء الدالة الصحيحة (هاد بس كنت عم جرب)
        }
        return response()->json([
            "success" => true,
            "message" => "Webhook received",
            "data" => []
        ], 200);
    }
}
