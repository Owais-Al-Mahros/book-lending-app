<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class ReturnOrderItemRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()->can(
            'returnBooks',
            $this->route('order')
        );
    }

    public function rules(): array
    {
        return [
            'quantity' => 'required|integer|min:1|max:5',
        ];
    }
}
