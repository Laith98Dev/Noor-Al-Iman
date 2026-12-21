<?php

declare(strict_types=1);

namespace App\Exceptions;

final class NotFound extends ApiException
{
    public function __construct(string $message = "Record not found.")
    {
        parent::__construct("NOT_FOUND", $message, 404);
    }
}
