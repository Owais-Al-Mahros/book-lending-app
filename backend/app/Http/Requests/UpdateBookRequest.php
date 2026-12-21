<?php

namespace App\Http\Requests;

use App\Rules\ValidIsbn;
use App\Support\Isbn;
use Illuminate\Foundation\Http\FormRequest;
use Illuminate\Validation\Validator;

class UpdateBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return $this->user()?->role === 'owner';
    }

    protected function prepareForValidation(): void
    {
        $isbn = $this->input('isbn');

        if (is_string($isbn)) {
            $normalized = Isbn::normalize($isbn);

            if (Isbn::isValid($normalized)) {
                $normalized = Isbn::toIsbn13($normalized);
            }

            $this->merge([
                'isbn' => $normalized === '' ? null : $normalized,
            ]);
        }
    }

    public function rules(): array
    {
        return [
            'title' => 'sometimes|required|string|max:255',
            'author' => 'sometimes|required|string|max:255',

            'isbn' => [
                'sometimes',
                'nullable',
                'string',
                new ValidIsbn,
            ],

            'price' => 'sometimes|required|numeric|decimal:0,2|min:0.50|max:99999999.99',
            'number_of_pages' => 'sometimes|required|integer|min:1|max:4294967295',
            'description' => 'sometimes|required|string|max:5000',

            'cover_image' => 'sometimes|required|image|mimes:jpg,jpeg,png,webp|max:2048',
            'remove_cover' => 'sometimes|boolean',

            'category_ids' => 'sometimes|required|array|list|min:1|max:20',
            'category_ids.*' => 'required|integer|distinct|exists:categories,id',

            'confirm_different_edition' => 'sometimes|boolean',

            'total_quantity' => 'missing',
            'available_quantity' => 'missing',
        ];
    }

    public function after(): array
    {
        return [
            function (Validator $validator) {
                if ($this->boolean('remove_cover') &&
                    $this->hasFile('cover_image')) {
                    $validator->errors()->add(
                        'cover_image',
                        'You cannot replace and remove the cover at the same time.'
                    );
                }
            },
        ];
    }
}
