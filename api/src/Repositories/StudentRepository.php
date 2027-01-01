<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use App\Exceptions\Conflict;
use App\Exceptions\NotFound;
use App\Exceptions\ValidationFailed;
use PDO;
use Throwable;

final class StudentRepository
{
    private const SUMMARY = "SELECT p.PersonID, p.FName, p.LName, s.IsActive, c.Classroom_ID, c.Name AS ClassroomName,
            (SELECT m.SurahName FROM Memorization_Record m WHERE m.S_ID = p.PersonID ORDER BY m.Date DESC, m.M_ID DESC LIMIT 1) AS LastSurah,
            (SELECT m.Date FROM Memorization_Record m WHERE m.S_ID = p.PersonID ORDER BY m.Date DESC, m.M_ID DESC LIMIT 1) AS LastSurahDate,
            (SELECT a.Status FROM Attendance_Record a WHERE a.S_ID = p.PersonID AND a.Date = CURDATE()) AS TodayStatus
        FROM Student s
        JOIN Person p ON p.PersonID = s.PersonID
        LEFT JOIN EnrollsIn e ON e.S_ID = s.PersonID
        LEFT JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
        WHERE 1 = 1";

    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function list(array $user, ?string $search = null, ?int $classroomId = null, ?bool $active = null): array
    {
        $scope = Scope::classroom($user);
        $sql = self::SUMMARY . $scope["sql"];
        $params = $scope["params"];

        if ($search !== null && $search !== "") {
            $sql .= " AND (p.FName LIKE ? OR p.LName LIKE ? OR CONCAT(p.FName, ' ', p.LName) LIKE ? OR p.PersonID = ?)";
            $like = "%" . $search . "%";
            array_push($params, $like, $like, $like, ctype_digit($search) ? intval($search) : 0);
        }
        if ($classroomId !== null) {
            $sql .= " AND c.Classroom_ID = ?";
            $params[] = $classroomId;
        }
        if ($active !== null) {
            $sql .= " AND s.IsActive = ?";
            $params[] = $active ? 1 : 0;
        }

        $stmt = $this->db->pdo()->prepare($sql . " ORDER BY p.FName, p.LName");
        $stmt->execute($params);

        return array_map([self::class, "toSummary"], $stmt->fetchAll());
    }

    public function unassigned(): array
    {
        $rows = $this->db->pdo()->query(self::SUMMARY . " AND s.IsActive = 1 AND e.S_ID IS NULL ORDER BY p.FName, p.LName")->fetchAll();

        return array_map([self::class, "toSummary"], $rows);
    }

    public function find(int $id): ?array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT p.PersonID, p.FName, p.LName, p.BOD, p.Gender, p.PhoneNumber, p.Street, p.ZipCode, z.City,
                TIMESTAMPDIFF(YEAR, p.BOD, CURDATE()) AS Age, s.IsActive, c.Classroom_ID, c.Name AS ClassroomName,
                (SELECT COUNT(DISTINCT m.SurahName) FROM Memorization_Record m WHERE m.S_ID = p.PersonID) AS MemCount,
                (SELECT COUNT(*) FROM Attendance_Record a WHERE a.S_ID = p.PersonID) AS AttTotal,
                (SELECT COUNT(*) FROM Attendance_Record a WHERE a.S_ID = p.PersonID AND a.Status <> 'Absent') AS AttCame,
                (SELECT COUNT(*) FROM TakenGift tg WHERE tg.S_ID = p.PersonID) AS GiftCount
             FROM Student s
             JOIN Person p ON p.PersonID = s.PersonID
             LEFT JOIN ZipCodes z ON z.ZipCode = p.ZipCode
             LEFT JOIN EnrollsIn e ON e.S_ID = s.PersonID
             LEFT JOIN Classroom c ON c.Classroom_ID = e.Classroom_ID
             WHERE s.PersonID = ?"
        );
        $stmt->execute([$id]);
        $r = $stmt->fetch();
        if (!$r) {
            return null;
        }

        return [
            "id" => intval($r["PersonID"]),
            "first_name" => $r["FName"],
            "last_name" => $r["LName"],
            "birth_date" => $r["BOD"],
            "age" => $r["Age"] === null ? null : intval($r["Age"]),
            "gender" => $r["Gender"],
            "phone" => $r["PhoneNumber"],
            "street" => $r["Street"],
            "zip_code" => $r["ZipCode"],
            "city" => $r["City"],
            "is_active" => boolval($r["IsActive"]),
            "classroom" => $r["Classroom_ID"] === null ? null : ["id" => intval($r["Classroom_ID"]), "name" => $r["ClassroomName"]],
            "stats" => [
                "memorization_count" => intval($r["MemCount"]),
                "attendance_rate" => intval($r["AttTotal"]) === 0 ? null : round(intval($r["AttCame"]) / intval($r["AttTotal"]), 2),
                "gifts_count" => intval($r["GiftCount"]),
            ],
        ];
    }

    public function create(array $in): int
    {
        $this->checkZip($in["zip_code"]);
        if (($in["classroom_id"] ?? null) !== null) {
            $this->checkRoomFor($in["classroom_id"]);
        }

        return $this->transaction(function (PDO $pdo) use ($in): int {
            $pdo->prepare(
                "INSERT INTO Person (FName, LName, BOD, Gender, Street, ZipCode, PhoneNumber) VALUES (?, ?, ?, ?, ?, ?, ?)"
            )->execute([
                $in["first_name"], $in["last_name"], $in["birth_date"] ?? null, $in["gender"] ?? null,
                $in["street"] ?? null, $in["zip_code"], $in["phone"] ?? null,
            ]);
            $id = intval($pdo->lastInsertId());
            $pdo->prepare("INSERT INTO Student (PersonID, IsActive) VALUES (?, 1)")->execute([$id]);
            if (($in["classroom_id"] ?? null) !== null) {
                $pdo->prepare("INSERT INTO EnrollsIn (Classroom_ID, S_ID) VALUES (?, ?)")->execute([$in["classroom_id"], $id]);
            }

            return $id;
        });
    }

    public function update(int $id, array $in): void
    {
        $this->checkZip($in["zip_code"]);
        $current = $this->currentClassroom($id);
        $moving = array_key_exists("classroom_id", $in) && $in["classroom_id"] !== $current;
        if ($moving && $in["classroom_id"] !== null) {
            $this->checkRoomFor($in["classroom_id"]);
        }

        $this->transaction(function (PDO $pdo) use ($id, $in, $moving): void {
            $pdo->prepare(
                "UPDATE Person SET FName = ?, LName = ?, BOD = ?, Gender = ?, Street = ?, ZipCode = ?, PhoneNumber = ? WHERE PersonID = ?"
            )->execute([
                $in["first_name"], $in["last_name"], $in["birth_date"] ?? null, $in["gender"] ?? null,
                $in["street"] ?? null, $in["zip_code"], $in["phone"] ?? null, $id,
            ]);
            if ($moving) {
                $pdo->prepare("DELETE FROM EnrollsIn WHERE S_ID = ?")->execute([$id]);
                if ($in["classroom_id"] !== null) {
                    $pdo->prepare("INSERT INTO EnrollsIn (Classroom_ID, S_ID) VALUES (?, ?)")->execute([$in["classroom_id"], $id]);
                }
            }
        });
    }

    public function setActive(int $id, bool $active): void
    {
        $this->db->pdo()->prepare("UPDATE Student SET IsActive = ? WHERE PersonID = ?")->execute([$active ? 1 : 0, $id]);
    }

    public function exists(int $id): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT 1 FROM Student WHERE PersonID = ?");
        $stmt->execute([$id]);

        return boolval($stmt->fetchColumn());
    }

    public function delete(int $id): void
    {
        $stmt = $this->db->pdo()->prepare("SELECT COUNT(*) FROM Attendance_Record WHERE S_ID = ?");
        $stmt->execute([$id]);
        if (intval($stmt->fetchColumn()) > 0) {
            throw new Conflict("STUDENT_HAS_ATTENDANCE", "This student has attendance records and cannot be deleted. Mark them inactive instead.");
        }

        $this->transaction(function (PDO $pdo) use ($id): void {
            $pdo->prepare("DELETE g FROM Gift g JOIN TakenGift tg ON tg.G_ID = g.G_ID WHERE tg.S_ID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM Memorization_Record WHERE S_ID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM EnrollsIn WHERE S_ID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM Student WHERE PersonID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM Person WHERE PersonID = ?")->execute([$id]);
        });
    }

    public static function toSummary(array $r): array
    {
        $summary = [
            "id" => intval($r["PersonID"]),
            "first_name" => $r["FName"],
            "last_name" => $r["LName"],
            "is_active" => boolval($r["IsActive"]),
            "classroom" => $r["Classroom_ID"] === null ? null : ["id" => intval($r["Classroom_ID"]), "name" => $r["ClassroomName"]],
        ];
        if (array_key_exists("LastSurah", $r)) {
            $summary["last_memorization"] = $r["LastSurah"] === null ? null : ["surah_name" => $r["LastSurah"], "date" => $r["LastSurahDate"]];
            $summary["today_status"] = $r["TodayStatus"];
        }

        return $summary;
    }

    private function currentClassroom(int $id): ?int
    {
        $stmt = $this->db->pdo()->prepare("SELECT Classroom_ID FROM EnrollsIn WHERE S_ID = ?");
        $stmt->execute([$id]);
        $value = $stmt->fetchColumn();

        return $value === false ? null : intval($value);
    }

    private function checkZip(string $zip): void
    {
        $stmt = $this->db->pdo()->prepare("SELECT 1 FROM ZipCodes WHERE ZipCode = ?");
        $stmt->execute([$zip]);
        if (!$stmt->fetchColumn()) {
            throw new ValidationFailed(["zip_code" => "This zip code is not in our list."]);
        }
    }

    private function checkRoomFor(int $classroomId): void
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT c.MaxSize, (SELECT COUNT(*) FROM EnrollsIn e WHERE e.Classroom_ID = c.Classroom_ID) AS Enrolled
             FROM Classroom c WHERE c.Classroom_ID = ?"
        );
        $stmt->execute([$classroomId]);
        $row = $stmt->fetch();
        if (!$row) {
            throw new ValidationFailed(["classroom_id" => "This classroom does not exist."]);
        }
        if (intval($row["Enrolled"]) >= intval($row["MaxSize"])) {
            throw new Conflict("CLASSROOM_FULL", "This classroom is full.");
        }
    }

    private function transaction(callable $work): mixed
    {
        $pdo = $this->db->pdo();
        $pdo->beginTransaction();
        try {
            $result = $work($pdo);
            $pdo->commit();

            return $result;
        } catch (Throwable $e) {
            $pdo->rollBack();
            throw $e;
        }
    }
}
