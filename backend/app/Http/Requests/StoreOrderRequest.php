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
            'items.*.book_id' => [
                'required',
                'integer',
                Rule::exists('books', 'id')->withoutTrashed(),
            ],
            'items.*.quantity' => 'required|integer|min:1|max:4294967295',
            'items.*.return_date' => 'required|date_format:Y-m-d|after_or_equal:'.now()->addDays(3)->toDateString(),
            'items.*.expected_price' => 'required|numeric|decimal:0,2|min:0|max:99999999.99',
            'items.*' => 'required|array:book_id,quantity,return_date,expected_price',
        ];
    }
}
