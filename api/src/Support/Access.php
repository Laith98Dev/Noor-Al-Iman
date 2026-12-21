<?php

declare(strict_types=1);

namespace App\Support;

use App\Exceptions\Forbidden;
use App\Exceptions\NotFound;
use App\Repositories\AccessRepository;

final class Access
{
    public function __construct(private readonly AccessRepository $repo)
    {
        // NOOP
    }

    public function canSeeClassroom(array $user, int $classroomId): bool
    {
        return self::allowed($user, $this->repo->classroomStaff($classroomId));
    }

    public function canSeeStudent(array $user, int $studentId): bool
    {
        return self::allowed($user, $this->repo->studentStaff($studentId));
    }

    public function assertClassroom(array $user, int $classroomId): void
    {
        $staff = $this->repo->classroomStaff($classroomId);
        if ($staff === null) {
            throw new NotFound("This classroom was not found.");
        }
        if (!self::allowed($user, $staff)) {
            throw new Forbidden();
        }
    }

    public function assertStudent(array $user, int $studentId): void
    {
        $staff = $this->repo->studentStaff($studentId);
        if ($staff === null) {
            throw new NotFound("This student was not found.");
        }
        if (!self::allowed($user, $staff)) {
            throw new Forbidden();
        }
    }

    public function assertTeacherOfStudent(array $user, int $studentId): void
    {
        $staff = $this->repo->studentStaff($studentId);
        if ($staff === null) {
            throw new NotFound("This student was not found.");
        }
        if ($user["role"] !== "teacher" || intval($staff["T_ID"]) !== $user["id"]) {
            throw new Forbidden("Only the teacher of this student can do this.");
        }
    }

    public function assertTeacherOfClassroom(array $user, int $classroomId, bool $allowAdmin = false): void
    {
        $staff = $this->repo->classroomStaff($classroomId);
        if ($staff === null) {
            throw new NotFound("This classroom was not found.");
        }
        if ($allowAdmin && $user["role"] === "admin") {
            return;
        }
        if ($user["role"] !== "teacher" || intval($staff["T_ID"]) !== $user["id"]) {
            throw new Forbidden("Only the teacher of this classroom can do this.");
        }
    }

    private static function allowed(array $user, ?array $staff): bool
    {
        if ($staff === null) {
            return false;
        }

        return match ($user["role"]) {
            "admin" => true,
            "teacher" => intval($staff["T_ID"]) === $user["id"],
            "supervisor" => intval($staff["Super_ID"]) === $user["id"],
            default => false,
        };
    }
}
