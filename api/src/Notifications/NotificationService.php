<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Uses the Factory to get each user's preferred channel, then the Strategy to send.
 * Adding or switching a channel never changes this class.
 */
final class NotificationService
{
    public function __construct(
        private readonly NotificationFactory $factory,
        private readonly DeliveryLog $log,
    ) {
        // NOOP
    }

    public function notify(User $user, Message $message, ?int $announcementId = null): DeliveryResult
    {
        $result = $this->factory->create($user->preferredChannel)->send($user, $message);
        $this->log->record($user, $message, $result, $announcementId);

        return $result;
    }

    /**
     * @param User[] $users
     * @return array{total: int, email: int, sms: int, push: int, failed: int}
     */
    public function notifyAll(array $users, Message $message, ?int $announcementId = null): array
    {
        $summary = ["total" => 0, NotificationFactory::EMAIL => 0, NotificationFactory::SMS => 0, NotificationFactory::PUSH => 0, "failed" => 0];
        foreach ($users as $user) {
            $result = $this->notify($user, $message, $announcementId);
            $summary["total"]++;
            $summary[$result->isFailed() ? "failed" : $result->channel]++;
        }

        return $summary;
    }
}
