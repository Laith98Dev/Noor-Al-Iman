<?php

declare(strict_types=1);

namespace App\Exceptions;

final class Conflict extends ApiException
{
    public function __construct(string $code, string $message)
    {
        parent::__construct($code, $message, 409);
    }
}
