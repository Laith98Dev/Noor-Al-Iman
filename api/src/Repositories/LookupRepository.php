<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;

final class LookupRepository
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function zip(string $zip): ?array
    {
        $stmt = $this->db->pdo()->prepare("SELECT ZipCode AS zip_code, City AS city, State AS state FROM ZipCodes WHERE ZipCode = ?");
        $stmt->execute([$zip]);

        return $stmt->fetch() ?: null;
    }

    public function staff(string $table): array
    {
        $table = $table === "Teacher" ? "Teacher" : "Supervisor";
        $rows = $this->db->pdo()->query(
            "SELECT p.PersonID AS id, CONCAT(p.FName, ' ', p.LName) AS name
             FROM $table x JOIN Person p ON p.PersonID = x.PersonID ORDER BY p.FName, p.LName"
        )->fetchAll();

        return array_map(static fn (array $r) => ["id" => intval($r["id"]), "name" => $r["name"]], $rows);
    }

    public function curricula(): array
    {
        $rows = $this->db->pdo()->query("SELECT Curriculum_ID AS id, CurriculumName AS name FROM Curriculum ORDER BY CurriculumName")->fetchAll();

        return array_map(static fn (array $r) => ["id" => intval($r["id"]), "name" => $r["name"]], $rows);
    }

    public function createCurriculum(string $name): array
    {
        $pdo = $this->db->pdo();
        $pdo->prepare("INSERT INTO Curriculum (CurriculumName) VALUES (?)")->execute([$name]);

        return ["id" => intval($pdo->lastInsertId()), "name" => $name];
    }
}
