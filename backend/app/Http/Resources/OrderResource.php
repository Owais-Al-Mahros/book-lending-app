<?php

namespace App\Http\Resources;

use App\Services\OrderService;
use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'user_id' => $this->user_id,
            'status' => $this->status->value,
            'payment_status' => $this->payment_status->value,
            'delivery_address' => $this->delivery_address,
            'payment_expires_at' => $this->payment_expires_at,
            'cancellation_reason' => $this->cancellation_reason,

            'total_price' => $this->whenLoaded(
                'orderItems',
                fn () => app(OrderService::class)
                    ->calculateOrderTotal($this->resource)
            ),

            'borrower' => $this->when(
                $request->user()?->role === 'owner'
                    && $this->relationLoaded('user'),
                fn () => [
                    'name' => $this->user->name,
                    'phone' => $this->user->phone,
                ]
            ),

            'items' => OrderItemResource::collection(
                $this->whenLoaded('orderItems')
            ),

            'created_at' => $this->created_at,
            'updated_at' => $this->updated_at,
        ];
    }
}
