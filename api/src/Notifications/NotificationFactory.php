<?php

declare(strict_types=1);

namespace App\Notifications;

use InvalidArgumentException;

/**
 * Factory: creates the right notification object from a channel name,
 * so the rest of the code never needs to know the concrete classes.
 */
final class NotificationFactory
{
    public const EMAIL = "email";
    public const SMS = "sms";
    public const PUSH = "push";
    public const CHANNELS = [self::EMAIL, self::SMS, self::PUSH];

    public function create(string $channel): Notification
    {
        return match ($channel) {
            self::EMAIL => new EmailNotification(),
            self::SMS => new SmsNotification(),
            self::PUSH => new PushNotification(),
            default => throw new InvalidArgumentException("Unknown notification channel: $channel"),
        };
    }
}
