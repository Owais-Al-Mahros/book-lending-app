<?php

namespace App\Rules;

use Closure;
use Illuminate\Contracts\Validation\ValidationRule;
use Illuminate\Translation\PotentiallyTranslatedString;

class ValidIsbn implements ValidationRule
{
    private function isValidIsbn13(string $isbn): bool
    {
        $sum = 0;

        for ($i = 0; $i < 12; $i++) {
            $weight = ($i % 2 === 0) ? 1 : 3;

            $sum += (int) $isbn[$i] * $weight;
        }

        $checkDigit = (10 - ($sum % 10)) % 10;

        return $checkDigit === (int) $isbn[12];
    }

    private function isValidIsbn10(string $isbn): bool
    {
        $sum = 0;

        for ($i = 0; $i < 10; $i++) {
            $digit = ($isbn[$i] === 'X') ? 10 : (int) $isbn[$i];

            $sum += $digit * (10 - $i);
        }

        return $sum % 11 === 0;
    }

    /**
     * Run the validation rule.
     *
     * @param  Closure(string, ?string=): PotentiallyTranslatedString  $fail
     */
    public function validate(string $attribute, mixed $value, Closure $fail): void
    {
        if (! is_string($value)) {
            $fail('The ISBN must be a string.');

            return;
        }

        $isbn = strtoupper(str_replace(['-', ' '], '', $value));

        $isbn10 = preg_match('/^[0-9]{9}[0-9X]\z/', $isbn);
        $isbn13 = preg_match('/^97[89][0-9]{10}\z/', $isbn);

        if (! $isbn10 && ! $isbn13) {
            $fail('The ISBN format is invalid.');

            return;
        }
        if ($isbn10 && ! $this->isValidIsbn10($isbn)) {
            $fail('The ISBN-10 checksum is invalid.');
        }

        if ($isbn13 && ! $this->isValidIsbn13($isbn)) {
            $fail('The ISBN-13 checksum is invalid.');
        }
    }
}
