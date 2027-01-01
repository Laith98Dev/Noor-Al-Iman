<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use PDO;
use Throwable;

final class AttendanceRepository
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function classroomRecords(int $classroomId, string $date): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT p.PersonID, p.FName, p.LName, s.IsActive, c.Classroom_ID, c.Name AS ClassroomName,
                a.Status, a.Notes
             FROM EnrollsIn e
             JOIN Student s ON s.PersonID = e.S_ID
             JOIN Person p ON p.PersonID = s.PersonID
             JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
             LEFT JOIN Attendance_Record a ON a.S_ID = s.PersonID AND a.Date = ?
             WHERE e.Classroom_ID = ? AND s.IsActive = 1
             ORDER BY p.FName, p.LName"
        );
        $stmt->execute([$date, $classroomId]);

        return array_map([self::class, "toClassroomRecord"], $stmt->fetchAll());
    }

    public function isActiveStudentEnrolled(int $classroomId, int $studentId): bool
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT 1 FROM EnrollsIn e
             JOIN Student s ON s.PersonID = e.S_ID
             WHERE e.Classroom_ID = ? AND e.S_ID = ? AND s.IsActive = 1"
        );
        $stmt->execute([$classroomId, $studentId]);

        return boolval($stmt->fetchColumn());
    }

    public function save(int $classroomId, string $date, array $records): void
    {
        $this->transaction(function (PDO $pdo) use ($classroomId, $date, $records): void {
            $teacher = $pdo->prepare("SELECT T_ID FROM Classroom WHERE Classroom_ID = ?");
            $teacher->execute([$classroomId]);
            $teacherId = intval($teacher->fetchColumn());
            $upsert = $pdo->prepare(
                "INSERT INTO Attendance_Record (Status, Notes, Date, T_ID, S_ID) VALUES (?, ?, ?, ?, ?)
                 ON DUPLICATE KEY UPDATE Status = VALUES(Status), Notes = VALUES(Notes), T_ID = VALUES(T_ID)"
            );
            foreach ($records as $record) {
                $upsert->execute([$record["status"], $record["notes"], $date, $teacherId, $record["student_id"]]);
            }
        });
    }

    public function history(int $studentId, ?string $from, ?string $to): array
    {
        $sql = "SELECT A_ID, S_ID, Date, Status, Notes, T_ID FROM Attendance_Record WHERE S_ID = ?";
        $params = [$studentId];
        if ($from !== null) {
            $sql .= " AND Date >= ?";
            $params[] = $from;
        }
        if ($to !== null) {
            $sql .= " AND Date <= ?";
            $params[] = $to;
        }
        $stmt = $this->db->pdo()->prepare($sql . " ORDER BY Date DESC, A_ID DESC");
        $stmt->execute($params);

        return array_map([self::class, "toHistoryRecord"], $stmt->fetchAll());
    }

    private static function toClassroomRecord(array $row): array
    {
        return [
            "student" => [
                "id" => intval($row["PersonID"]),
                "first_name" => $row["FName"],
                "last_name" => $row["LName"],
                "is_active" => boolval($row["IsActive"]),
                "classroom" => ["id" => intval($row["Classroom_ID"]), "name" => $row["ClassroomName"]],
            ],
            "status" => $row["Status"],
            "notes" => $row["Notes"],
        ];
    }

    private static function toHistoryRecord(array $row): array
    {
        return [
            "id" => intval($row["A_ID"]),
            "student_id" => intval($row["S_ID"]),
            "date" => $row["Date"],
            "status" => $row["Status"],
            "notes" => $row["Notes"],
            "teacher_id" => intval($row["T_ID"]),
        ];
    }

    private function transaction(callable $work): void
    {
        $pdo = $this->db->pdo();
        $pdo->beginTransaction();
        try {
            $work($pdo);
            $pdo->commit();
        } catch (Throwable $e) {
            $pdo->rollBack();
            throw $e;
        }
    }
}
