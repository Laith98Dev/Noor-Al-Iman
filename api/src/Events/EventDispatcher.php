<?php

declare(strict_types=1);

namespace App\Events;

/**
 * Subject of the Observer pattern. Code that raises an event does not know who listens,
 * so new reactions can be added without touching it.
 */
final class EventDispatcher
{
    /** @var array<class-string, EventListener[]> */
    private array $listeners = [];

    public function subscribe(string $eventClass, EventListener $listener): void
    {
        $this->listeners[$eventClass][] = $listener;
    }

    public function dispatch(object $event): void
    {
        foreach ($this->listeners[$event::class] ?? [] as $listener) {
            $listener->handle($event);
        }
    }
}
