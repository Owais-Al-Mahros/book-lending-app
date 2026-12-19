<?php

namespace App\Http\Requests;

use App\Models\Order;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Rule;

class StoreOrderRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can('create', Order::class);
    }

    public function rules(): array
    {
        return [
            'delivery_address' => 'required|string|max:500',
            'items' => 'required|array|list|min:1',
            'items.*' => 'required|array:book_id,quantity,borrowing_days,expected_price',
            'items.*.book_id' => [
                'required',
                'integer',
                Rule::exists('books', 'id')->withoutTrashed(),
            ],
            'items.*.quantity' => 'required|integer|min:1|max:4294967295',
            'items.*.borrowing_days' => 'required|integer|min:1|max:14',
            'items.*.expected_price' => 'required|numeric|decimal:0,2|min:0.50|max:99999999.99', // min changed from 0 to 0.50
        ];
    }
}
