<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Concrete strategy. Sending real email needs a mail server, so this one only simulates it
 * and records what would have been sent.
 */
final class EmailNotification implements Notification
{
    public function channel(): string
    {
        return NotificationFactory::EMAIL;
    }

    public function send(User $user, Message $message): DeliveryResult
    {
        if ($user->email === null || $user->email === "") {
            return new DeliveryResult($this->channel(), DeliveryResult::FAILED, null, "This user has no email address.");
        }

        return new DeliveryResult($this->channel(), DeliveryResult::SIMULATED, $user->email, "Email to {$user->email} with subject \"{$message->title}\".");
    }
}
