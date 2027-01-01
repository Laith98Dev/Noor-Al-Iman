<?php

declare(strict_types=1);

namespace App\Exceptions;

final class BadRequest extends ApiException
{
    public function __construct(string $message = "The request body is not valid JSON.")
    {
        parent::__construct("BAD_REQUEST", $message, 400);
    }
}
