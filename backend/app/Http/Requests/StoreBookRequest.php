<?php

namespace App\Http\Requests;

use App\Rules\ValidIsbn;
use Illuminate\Foundation\Http\FormRequest;

class StoreBookRequest extends FormRequest
{
    /**
     * Determine if the user is authorized to make this request.
     */
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        $isbn = $this->input('isbn');

        if (is_string($isbn)) {
            $normalized = strtoupper(str_replace(['-', ' '], '', $isbn));

            $this->merge([
                'isbn' => $normalized === '' ? null : $normalized,
            ]);
        }
    }

    public function rules(): array
    {
        return [
            'title' => 'required|string|max:255',
            'author' => 'required|string|max:255',
            'isbn' => [
                'nullable',
                'string',
                new ValidIsbn,
                'unique:books,isbn',
            ],
            'price' => 'required|numeric|decimal:0,2|min:0|max:99999999.99',
            'total_quantity' => 'required|integer|min:0|max:4294967295',
            'description' => 'required|string|max:5000',
            'cover_image' => 'nullable|image|mimes:jpg,jpeg,png,webp|max:2048',
            'category_ids' => 'required|array|list|min:1|max:20',
            'category_ids.*' => 'required|integer|distinct|exists:categories,id',
            'use_external_cover' => 'sometimes|boolean|declined',
        ];
    }
}
