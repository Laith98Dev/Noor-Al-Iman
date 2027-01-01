<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use PDO;

final class DashboardRepository
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function adminTotals(): array
    {
        $row = $this->db->pdo()->query(
            "SELECT (SELECT COUNT(*) FROM Student WHERE IsActive = 1) AS Students,
                    (SELECT COUNT(*) FROM Classroom) AS Classrooms,
                    (SELECT AVG(Status <> 'Absent') FROM Attendance_Record
                      WHERE Date >= DATE_FORMAT(CURDATE(), '%Y-%m-01')) AS Rate"
        )->fetch();

        return [
            "students" => intval($row["Students"]),
            "classrooms" => intval($row["Classrooms"]),
            "attendance_rate_month" => $row["Rate"] === null ? null : round(floatval($row["Rate"]), 2),
        ];
    }

    public function teacherMarkedToday(int $teacherId): bool
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT NOT EXISTS (
                SELECT 1 FROM EnrollsIn e
                JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
                JOIN Student s ON s.PersonID = e.S_ID AND s.IsActive = 1
                LEFT JOIN Attendance_Record a ON a.S_ID = e.S_ID AND a.Date = CURDATE()
                WHERE c.T_ID = ? AND a.A_ID IS NULL
             )"
        );
        $stmt->execute([$teacherId]);

        return boolval($stmt->fetchColumn());
    }

    public function weekRates(int $supervisorId): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT e.Classroom_ID, AVG(a.Status <> 'Absent') AS Rate
             FROM Attendance_Record a
             JOIN EnrollsIn e ON e.S_ID = a.S_ID
             JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
             WHERE c.Super_ID = ? AND a.Date >= CURDATE() - INTERVAL 6 DAY
             GROUP BY e.Classroom_ID"
        );
        $stmt->execute([$supervisorId]);

        return array_map(static fn ($r) => round(floatval($r), 2), $stmt->fetchAll(PDO::FETCH_KEY_PAIR));
    }

    public function needsAttention(int $supervisorId): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT p.PersonID, p.FName, p.LName, s.IsActive, c.Classroom_ID, c.Name AS ClassroomName, COUNT(*) AS Absences
             FROM Attendance_Record a
             JOIN Student s ON s.PersonID = a.S_ID
             JOIN Person p ON p.PersonID = s.PersonID
             JOIN EnrollsIn e ON e.S_ID = s.PersonID
             JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
             WHERE c.Super_ID = ? AND s.IsActive = 1 AND a.Status = 'Absent'
               AND a.Date >= DATE_FORMAT(CURDATE(), '%Y-%m-01')
             GROUP BY p.PersonID, p.FName, p.LName, s.IsActive, c.Classroom_ID, c.Name
             HAVING COUNT(*) >= 3
             ORDER BY Absences DESC"
        );
        $stmt->execute([$supervisorId]);

        return array_map(
            static fn (array $r) => StudentRepository::toSummary($r) + ["absences_month" => intval($r["Absences"])],
            $stmt->fetchAll()
        );
    }
}
