<?php

declare(strict_types=1);

namespace App\Exceptions;

final class ValidationFailed extends ApiException
{
    public function __construct(array $fields, string $message = "Please check the highlighted fields.")
    {
        parent::__construct("VALIDATION_FAILED", $message, 422, $fields);
    }
}
