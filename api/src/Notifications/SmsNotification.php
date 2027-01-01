<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Concrete strategy. Real SMS needs paid credits, so this one only simulates it.
 * An SMS holds at most 160 characters, so longer messages are shortened.
 */
final class SmsNotification implements Notification
{
    public const MAX_LENGTH = 160;

    public function channel(): string
    {
        return NotificationFactory::SMS;
    }

    public function send(User $user, Message $message): DeliveryResult
    {
        if ($user->phone === null || $user->phone === "") {
            return new DeliveryResult($this->channel(), DeliveryResult::FAILED, null, "This user has no phone number.");
        }

        return new DeliveryResult($this->channel(), DeliveryResult::SIMULATED, $user->phone, "SMS to {$user->phone}: " . self::shorten($message->title . ": " . $message->body));
    }

    public static function shorten(string $text): string
    {
        return mb_strlen($text) <= self::MAX_LENGTH ? $text : mb_substr($text, 0, self::MAX_LENGTH - 3) . "...";
    }
}
