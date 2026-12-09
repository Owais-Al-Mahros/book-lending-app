<?php

namespace App\Exceptions;

use App\Models\Book;
use RuntimeException;

class DuplicateBookException extends RuntimeException
{
    public function __construct(public readonly Book $book)
    {
        parent::__construct('A book with this ISBN already exists.');
    }
}
