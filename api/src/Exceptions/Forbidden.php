<?php

declare(strict_types=1);

namespace App\Exceptions;

final class Forbidden extends ApiException
{
    public function __construct(string $message = "You do not have access to this.")
    {
        parent::__construct("FORBIDDEN", $message, 403);
    }
}
