<?php

declare(strict_types=1);

namespace App\Exceptions;

final class Unauthenticated extends ApiException
{
    public function __construct(string $message = "Please log in again.")
    {
        parent::__construct("UNAUTHENTICATED", $message, 401);
    }
}
