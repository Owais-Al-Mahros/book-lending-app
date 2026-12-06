<?php

namespace App\Http\Requests;

use App\Rules\ValidIsbn;
use Illuminate\Foundation\Http\FormRequest;

class LookupBookRequest extends FormRequest
{
    public function authorize(): bool
    {
        return true;
    }

    protected function prepareForValidation(): void
    {
        $isbn = $this->route('isbn');

        if (is_string($isbn)) {
            $isbn = strtoupper(
                str_replace(['-', ' '], '', $isbn)
            );
        }

        $this->merge(['isbn' => $isbn]);
    }

    public function rules(): array
    {
        return [
            'isbn' => ['required', 'string', new ValidIsbn],
        ];
    }
}
