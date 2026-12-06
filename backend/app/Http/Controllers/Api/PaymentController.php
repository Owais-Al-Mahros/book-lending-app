<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Contracts\PaymentGateway;
use Illuminate\Http\Request;

class PaymentController extends Controller
{
    public function __construct(private PaymentGateway $paymentService) {}

    public function createIntent(Request $request)
    {
        $data = $request->validate([
            "amount" => "required|integer|min:50",
            "orderId" => "required|integer"
        ]);

        return $this->paymentService->createIntent($data["amount"], $data["orderId"]);
    }
}
