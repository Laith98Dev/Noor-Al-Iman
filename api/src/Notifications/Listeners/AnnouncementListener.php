<?php

declare(strict_types=1);

namespace App\Notifications\Listeners;

use App\Events\AnnouncementPosted;
use App\Events\EventListener;
use App\Notifications\Message;
use App\Notifications\NotificationService;
use App\Notifications\RecipientDirectory;

/**
 * When the admin posts an announcement, send it to everyone in its audience.
 */
final class AnnouncementListener implements EventListener
{
    public function __construct(
        private readonly NotificationService $service,
        private readonly RecipientDirectory $directory,
    ) {
        // NOOP
    }

    public function handle(object $event): void
    {
        if (!$event instanceof AnnouncementPosted) {
            return;
        }
        $users = $this->directory->forAudience($event->audience, $event->senderId);
        $this->service->notifyAll($users, new Message($event->title, $event->body), $event->announcementId);
    }
}
