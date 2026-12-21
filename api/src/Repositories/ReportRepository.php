<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;

final class ReportRepository
{
    private const STUDENT_CLASS = " LEFT JOIN EnrollsIn e ON e.S_ID = p.PersonID LEFT JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID";

    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function attendanceSummary(array $user, string $from, string $to): array
    {
        $scope = Scope::classroom($user);
        $stmt = $this->db->pdo()->prepare(
            "SELECT p.PersonID, CONCAT(p.FName, ' ', p.LName) AS Name, COUNT(*) AS Total,
                SUM(a.Status = 'Present') AS Present, SUM(a.Status = 'Absent') AS Absent, SUM(a.Status = 'Late') AS Late
             FROM Attendance_Record a
             JOIN Person p ON p.PersonID = a.S_ID" . self::STUDENT_CLASS . "
             WHERE a.Date BETWEEN ? AND ?" . $scope["sql"] . "
             GROUP BY p.PersonID, p.FName, p.LName
             ORDER BY Absent DESC, Name"
        );
        $stmt->execute([$from, $to, ...$scope["params"]]);

        return array_map(static fn (array $r) => [
            "student_id" => intval($r["PersonID"]),
            "name" => $r["Name"],
            "total" => intval($r["Total"]),
            "present" => intval($r["Present"]),
            "absent" => intval($r["Absent"]),
            "late" => intval($r["Late"]),
        ], $stmt->fetchAll());
    }

    public function studentsWithoutGifts(array $user): array
    {
        $scope = Scope::classroom($user);
        $stmt = $this->db->pdo()->prepare(
            "SELECT p.PersonID, p.FName, p.LName, s.IsActive, c.Classroom_ID, c.Name AS ClassroomName
             FROM Student s
             JOIN Person p ON p.PersonID = s.PersonID" . self::STUDENT_CLASS . "
             WHERE s.IsActive = 1
               AND NOT EXISTS (SELECT 1 FROM TakenGift tg WHERE tg.S_ID = s.PersonID)" . $scope["sql"] . "
             ORDER BY p.FName, p.LName"
        );
        $stmt->execute($scope["params"]);

        return array_map([StudentRepository::class, "toSummary"], $stmt->fetchAll());
    }

    public function classesAboveAverage(array $user): array
    {
        $scope = Scope::classroom($user);
        $average = floatval($this->db->pdo()->query(
            "SELECT COALESCE(AVG(cnt), 0) FROM (SELECT COUNT(*) AS cnt FROM EnrollsIn GROUP BY Classroom_ID) t"
        )->fetchColumn());

        $stmt = $this->db->pdo()->prepare(
            "SELECT c.Classroom_ID, c.Name, COUNT(e.S_ID) AS Total
             FROM Classroom c
             JOIN EnrollsIn e ON e.Classroom_ID = c.Classroom_ID
             WHERE 1 = 1" . $scope["sql"] . "
             GROUP BY c.Classroom_ID, c.Name
             HAVING COUNT(e.S_ID) > ?
             ORDER BY Total DESC"
        );
        $stmt->execute([...$scope["params"], $average]);

        return [
            "average" => round($average, 2),
            "classes" => array_map(static fn (array $r) => [
                "id" => intval($r["Classroom_ID"]),
                "name" => $r["Name"],
                "total_students" => intval($r["Total"]),
            ], $stmt->fetchAll()),
        ];
    }

    public function memorizationCount(array $user, string $from, string $to): int
    {
        $scope = Scope::classroom($user);
        $stmt = $this->db->pdo()->prepare(
            "SELECT COUNT(*) FROM Memorization_Record m
             JOIN Person p ON p.PersonID = m.S_ID" . self::STUDENT_CLASS . "
             WHERE m.Date BETWEEN ? AND ?" . $scope["sql"]
        );
        $stmt->execute([$from, $to, ...$scope["params"]]);

        return intval($stmt->fetchColumn());
    }
}
