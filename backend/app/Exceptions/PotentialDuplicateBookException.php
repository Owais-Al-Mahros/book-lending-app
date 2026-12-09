<?php

namespace App\Exceptions;

use Illuminate\Database\Eloquent\Collection;
use RuntimeException;

class PotentialDuplicateBookException extends RuntimeException
{
    public function __construct(public readonly Collection $books)
    {
        parent::__construct('Similar books already exist. Please confirm that this is a different edition.');
    }
}
