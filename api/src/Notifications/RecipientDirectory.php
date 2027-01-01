<?php

declare(strict_types=1);

namespace App\Notifications;

/**
 * Finds who should receive a notification. Implemented by the database repository.
 */
interface RecipientDirectory
{
    /** @return User[] */
    public function forAudience(string $audience, int $exceptId): array;

    /** @return User[] */
    public function supervisorsOfStudent(int $studentId): array;

    public function studentName(int $studentId): string;
}
