<?php

namespace App\Support;

use InvalidArgumentException;

class Isbn
{
    public static function normalize(string $isbn): string
    {
        return strtoupper(str_replace(['-', ' '], '', $isbn));
    }

    public static function isValid(string $isbn): bool
    {
        $isbn = self::normalize($isbn);

        if (preg_match('/^[0-9]{9}[0-9X]\z/', $isbn)) {
            return self::isValidIsbn10($isbn);
        }

        if (preg_match('/^97[89][0-9]{10}\z/', $isbn)) {
            return self::calculateCheckDigit13(substr($isbn, 0, 12))
                === (int) $isbn[12];
        }

        return false;
    }

    public static function toIsbn13(string $isbn): string
    {
        $isbn = self::normalize($isbn);

        if (! self::isValid($isbn)) {
            throw new InvalidArgumentException('Invalid ISBN.');
        }

        if (strlen($isbn) === 13) {
            return $isbn;
        }

        $base = '978'.substr($isbn, 0, 9);

        return $base.self::calculateCheckDigit13($base);
    }

    private static function isValidIsbn10(string $isbn): bool
    {
        $sum = 0;

        for ($i = 0; $i < 10; $i++) {
            $digit = $isbn[$i] === 'X' ? 10 : (int) $isbn[$i];

            $sum += $digit * (10 - $i);
        }

        return $sum % 11 === 0;
    }

    private static function calculateCheckDigit13(string $base): int
    {
        $sum = 0;

        for ($i = 0; $i < 12; $i++) {
            $weight = $i % 2 === 0 ? 1 : 3;

            $sum += (int) $base[$i] * $weight;
        }

        return (10 - ($sum % 10)) % 10;
    }
}
