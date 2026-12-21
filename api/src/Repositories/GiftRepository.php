<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use PDO;
use Throwable;

final class GiftRepository
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function types(): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT gt.TypeName, COUNT(g.G_ID) AS TimesGiven
             FROM GiftType gt
             LEFT JOIN Gift g ON g.Name = gt.TypeName
             GROUP BY gt.TypeName
             ORDER BY gt.TypeName"
        );
        $stmt->execute();

        return array_map(static fn (array $row): array => [
            "name" => $row["TypeName"],
            "times_given" => intval($row["TimesGiven"]),
        ], $stmt->fetchAll());
    }

    public function typeExists(string $name): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT 1 FROM GiftType WHERE TypeName = ?");
        $stmt->execute([$name]);

        return boolval($stmt->fetchColumn());
    }

    public function createType(string $name): array
    {
        $this->db->pdo()->prepare("INSERT INTO GiftType (TypeName) VALUES (?)")->execute([$name]);

        return ["name" => $name, "times_given" => 0];
    }

    public function list(int $studentId): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT g.G_ID, g.Name, tg.S_ID, gg.T_ID, p.FName, p.LName, tg.Date
             FROM TakenGift tg
             JOIN Gift g ON g.G_ID = tg.G_ID
             JOIN GiveGift gg ON gg.G_ID = g.G_ID
             JOIN Person p ON p.PersonID = gg.T_ID
             WHERE tg.S_ID = ?
             ORDER BY tg.Date DESC, g.G_ID DESC"
        );
        $stmt->execute([$studentId]);

        return array_map([self::class, "toEvent"], $stmt->fetchAll());
    }

    public function isActive(int $studentId): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT IsActive FROM Student WHERE PersonID = ?");
        $stmt->execute([$studentId]);

        return boolval($stmt->fetchColumn());
    }

    public function create(int $studentId, int $teacherId, string $typeName, string $date): array
    {
        return $this->transaction(function (PDO $pdo) use ($studentId, $teacherId, $typeName, $date): array {
            $pdo->prepare("INSERT INTO Gift (Name) VALUES (?)")->execute([$typeName]);
            $giftId = intval($pdo->lastInsertId());
            $pdo->prepare("INSERT INTO GiveGift (G_ID, T_ID, Date) VALUES (?, ?, ?)")->execute([$giftId, $teacherId, $date]);
            $pdo->prepare("INSERT INTO TakenGift (G_ID, S_ID, Date) VALUES (?, ?, ?)")->execute([$giftId, $studentId, $date]);
            $stmt = $pdo->prepare("SELECT FName, LName FROM Person WHERE PersonID = ?");
            $stmt->execute([$teacherId]);
            $teacher = $stmt->fetch();

            return [
                "gift_id" => $giftId,
                "gift_name" => $typeName,
                "student_id" => $studentId,
                "teacher" => ["id" => $teacherId, "name" => $teacher["FName"] . " " . $teacher["LName"]],
                "date" => $date,
            ];
        });
    }

    private static function toEvent(array $row): array
    {
        return [
            "gift_id" => intval($row["G_ID"]),
            "gift_name" => $row["Name"],
            "student_id" => intval($row["S_ID"]),
            "teacher" => ["id" => intval($row["T_ID"]), "name" => $row["FName"] . " " . $row["LName"]],
            "date" => $row["Date"],
        ];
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
