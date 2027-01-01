<?php

declare(strict_types=1);

namespace App\Events;

/**
 * Observer: reacts to an event it subscribed to.
 */
interface EventListener
{
    public function handle(object $event): void;
}
