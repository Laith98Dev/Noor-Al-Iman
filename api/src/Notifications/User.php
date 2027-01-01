<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * The person who receives a notification, with the channel they prefer.
 */
final class User
{
    public function __construct(
        public readonly int $id,
        public readonly string $name,
        public readonly ?string $email,
        public readonly ?string $phone,
        public readonly string $preferredChannel = NotificationFactory::PUSH,
    ) {
        // NOOP
    }
}
