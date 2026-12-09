<?php

namespace App\Http\Requests;

use Illuminate\Foundation\Http\FormRequest;

class IndexBookRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    public function rules(): array
    {
        return [
            'category_ids' => 'sometimes|array|list|max:20',
            'category_ids.*' => 'required|integer|distinct|exists:categories,id',
            'per_page' => 'sometimes|integer|min:1|max:50',
            'search' => 'sometimes|nullable|string|max:100',
            'page' => 'sometimes|integer|min:1',
        ];
    }
}
