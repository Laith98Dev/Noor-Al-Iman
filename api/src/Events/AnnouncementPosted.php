<?php

declare(strict_types=1);

namespace App\Events;

final class AnnouncementPosted
{
    public function __construct(
        public readonly int $announcementId,
        public readonly string $title,
        public readonly string $body,
        public readonly string $audience,
        public readonly int $senderId,
    ) {
        // NOOP
    }
}
