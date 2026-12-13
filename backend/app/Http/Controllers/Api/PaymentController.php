<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\PaymentFailedException;
use App\Http\Controllers\Controller;
use App\Http\Requests\CreatePaymentIntentRequest;
use App\Models\Order;
use App\Services\PaymentService;
use App\Support\ApiResponse;

class PaymentController extends Controller
{
    public function __construct(private PaymentService $paymentService) {}

    public function createIntent(CreatePaymentIntentRequest $request)
    {
        $data = $request->validated();

        $order = Order::findOrFail($data['orderId']);

        try {
            $clientSecret = $this->paymentService->createPaymentIntent(
                $request->user(),
                $order
            );
        } catch (PaymentFailedException $e) {
            return ApiResponse::error($e->getMessage(), 502, []);
        }

        return ApiResponse::success(['client_secret' => $clientSecret], 'Payment intent ready', 200);
    }
}
