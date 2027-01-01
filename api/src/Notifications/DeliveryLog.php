<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Where NotificationService records each delivery. The database repository implements it,
 * and unit tests use a simple in-memory version.
 */
interface DeliveryLog
{
    public function record(User $user, Message $message, DeliveryResult $result, ?int $announcementId): void;
}
