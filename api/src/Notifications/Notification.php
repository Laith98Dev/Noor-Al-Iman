<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Strategy interface: every delivery channel sends a message in its own way.
 * NotificationService only talks to this interface, so channels can change freely.
 */
interface Notification
{
    public function channel(): string;

    public function send(User $user, Message $message): DeliveryResult;
}
