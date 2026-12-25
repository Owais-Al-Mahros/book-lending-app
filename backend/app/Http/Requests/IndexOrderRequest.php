<?php

namespace App\Http\Requests;

use App\Enums\OrderStatus;
use App\Enums\PaymentStatus;
use App\Models\Order;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class IndexOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('viewAny', Order::class);
    }

    public function rules(): array
    {
        return [
            'per_page' => 'sometimes|integer|min:1|max:50',
            'page' => 'sometimes|integer|min:1',
            'status' => [
                'sometimes',
                'required',
                Rule::enum(OrderStatus::class),
            ],

            'payment_status' => [
                'sometimes',
                'required',
                Rule::enum(PaymentStatus::class),
            ],
        ];
    }
}
