<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;

final class AccessRepository
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function classroomStaff(int $classroomId): ?array
    {
        $stmt = $this->db->pdo()->prepare("SELECT T_ID, Super_ID FROM Classroom WHERE Classroom_ID = ?");
        $stmt->execute([$classroomId]);

        return $stmt->fetch() ?: null;
    }

    public function studentStaff(int $studentId): ?array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT s.PersonID, c.T_ID, c.Super_ID
             FROM Student s
             LEFT JOIN EnrollsIn e ON e.S_ID = s.PersonID
             LEFT JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
             WHERE s.PersonID = ?"
        );
        $stmt->execute([$studentId]);

        return $stmt->fetch() ?: null;
    }
}
