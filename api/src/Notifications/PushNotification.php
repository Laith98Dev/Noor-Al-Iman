<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Concrete strategy. The message waits in a queue until the user's app asks for it,
 * then the app shows it as a phone notification.
 */
final class PushNotification implements Notification
{
    public function channel(): string
    {
        return NotificationFactory::PUSH;
    }

    public function send(User $user, Message $message): DeliveryResult
    {
        return new DeliveryResult($this->channel(), DeliveryResult::QUEUED, "app", "Push to {$user->name}'s app: \"{$message->title}\".");
    }
}
