<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use PDO;
use Throwable;

final class MemorizationRepository
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function list(int $studentId): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT M_ID, S_ID, SurahName, FromVerse, ToVerse, Evaluation, Notes, Date
             FROM Memorization_Record WHERE S_ID = ? ORDER BY Date DESC, M_ID DESC"
        );
        $stmt->execute([$studentId]);

        return array_map([self::class, "toRecord"], $stmt->fetchAll());
    }

    public function create(int $studentId, array $in): array
    {
        return $this->transaction(function (PDO $pdo) use ($studentId, $in): array {
            $stmt = $pdo->prepare("SELECT COALESCE(MAX(M_ID), 0) + 1 FROM Memorization_Record WHERE S_ID = ? FOR UPDATE");
            $stmt->execute([$studentId]);
            $mId = intval($stmt->fetchColumn());
            $pdo->prepare(
                "INSERT INTO Memorization_Record (M_ID, S_ID, SurahName, FromVerse, ToVerse, Evaluation, Notes, Date)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?)"
            )->execute([
                $mId, $studentId, $in["surah_name"], $in["from_verse"], $in["to_verse"],
                $in["evaluation"] ?? null, $in["notes"] ?? null, $in["date"],
            ]);

            return [
                "m_id" => $mId,
                "student_id" => $studentId,
                "surah_name" => $in["surah_name"],
                "from_verse" => $in["from_verse"],
                "to_verse" => $in["to_verse"],
                "verses_count" => $in["to_verse"] - $in["from_verse"] + 1,
                "evaluation" => $in["evaluation"] ?? null,
                "notes" => $in["notes"] ?? null,
                "date" => $in["date"],
            ];
        });
    }

    public function isActive(int $studentId): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT IsActive FROM Student WHERE PersonID = ?");
        $stmt->execute([$studentId]);

        return boolval($stmt->fetchColumn());
    }

    private static function toRecord(array $row): array
    {
        return [
            "m_id" => intval($row["M_ID"]),
            "student_id" => intval($row["S_ID"]),
            "surah_name" => $row["SurahName"],
            "from_verse" => intval($row["FromVerse"]),
            "to_verse" => intval($row["ToVerse"]),
            "verses_count" => intval($row["ToVerse"]) - intval($row["FromVerse"]) + 1,
            "evaluation" => $row["Evaluation"],
            "notes" => $row["Notes"],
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
