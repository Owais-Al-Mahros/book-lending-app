<?php

namespace App\Http\Resources;

use Illuminate\Http\Request;
use Illuminate\Http\Resources\Json\JsonResource;

class OrderItemResource extends JsonResource
{
    public function toArray(Request $request): array
    {
        return [
            'id' => $this->id,
            'book' => new BookResource($this->whenLoaded('book')),
            'quantity' => $this->quantity,
            'borrowing_days' => $this->borrowing_days,
            'price' => $this->price,
            'return_date' => $this->return_date?->format('Y-m-d'),
            'returned_quantity' => $this->returned_quantity,
            'remaining_quantity' => $this->quantity - $this->returned_quantity,
        ];
    }
}
