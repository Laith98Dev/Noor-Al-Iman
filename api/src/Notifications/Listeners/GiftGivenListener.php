<?php

declare(strict_types=1);

namespace App\Notifications\Listeners;

use App\Events\EventListener;
use App\Events\GiftGiven;
use App\Notifications\Message;
use App\Notifications\NotificationService;
use App\Notifications\RecipientDirectory;

/**
 * When a teacher gives a gift, tell the supervisor of the student's classroom.
 */
final class GiftGivenListener implements EventListener
{
    public const TITLE = "Gift given";

    public function __construct(
        private readonly NotificationService $service,
        private readonly RecipientDirectory $directory,
    ) {
        // NOOP
    }

    public function handle(object $event): void
    {
        if (!$event instanceof GiftGiven) {
            return;
        }
        $body = "{$event->teacherName} gave a {$event->giftName} to {$this->directory->studentName($event->studentId)}.";
        $this->service->notifyAll($this->directory->supervisorsOfStudent($event->studentId), new Message(self::TITLE, $body));
    }
}
