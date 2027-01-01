<?php

declare(strict_types=1);

namespace App\Notifications;

final class DeliveryResult
{
    public const SIMULATED = "simulated";
    public const QUEUED = "queued";
    public const FAILED = "failed";

    public function __construct(
        public readonly string $channel,
        public readonly string $status,
        public readonly ?string $destination,
        public readonly string $detail,
    ) {
        // NOOP
    }

    public function isFailed(): bool
    {
        return $this->status === self::FAILED;
    }
}
