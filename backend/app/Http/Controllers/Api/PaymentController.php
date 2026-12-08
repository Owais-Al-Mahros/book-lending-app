<?php

namespace App\Http\Controllers\Api;

use App\Contracts\PaymentGateway;
use App\Exceptions\PaymentFailedException;
use App\Http\Controllers\Controller;
use App\Http\Requests\CreatePaymentIntentRequest;
use App\Support\ApiResponse;

class PaymentController extends Controller
{
    public function __construct(private PaymentGateway $paymentGateway) {}

    public function createIntent(CreatePaymentIntentRequest $request)
    {
        $data = $request->validated();

        try {
            $clientSecret = $this->paymentGateway->createIntent($data['amount'], $data['orderId']);
        } catch (PaymentFailedException $e) {
            return ApiResponse::error($e->getMessage(), 502, []);
        }

        return ApiResponse::success(['client_secret' => $clientSecret], 'Payment intent created', 201);
    }
}
