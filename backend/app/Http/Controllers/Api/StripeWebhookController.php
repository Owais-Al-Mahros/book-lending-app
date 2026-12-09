<?php

namespace App\Http\Controllers\Api;

use App\Exceptions\InvalidWebhookSignatureException;
use App\Http\Controllers\Controller;
use App\Services\StripeWebhookService;
use App\Support\ApiResponse;
use Illuminate\Http\Request;

class StripeWebhookController extends Controller
{
    public function handle(Request $request, StripeWebhookService $service)
    {
        try {
            $service->process($request->getContent(), $request->header('Stripe-Signature'));
        } catch (InvalidWebhookSignatureException $e) {
            return ApiResponse::error($e->getMessage(), 400, []);
        }

        return ApiResponse::success([], 'Webhook received');
    }
}
