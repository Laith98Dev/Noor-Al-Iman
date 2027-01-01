<?php

declare(strict_types=1);

namespace App\Events;

final class GiftGiven
{
    public function __construct(
        public readonly int $studentId,
        public readonly string $giftName,
        public readonly string $teacherName,
    ) {
        // NOOP
    }
}
