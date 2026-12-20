<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;

final class ClassroomRepository
{
    private const SELECT = "SELECT c.Classroom_ID, c.Name, c.MaxSize, c.T_ID, c.Super_ID, c.Curr_ID,
            CONCAT(t.FName, ' ', t.LName) AS TeacherName,
            CONCAT(s.FName, ' ', s.LName) AS SupervisorName,
            cu.CurriculumName,
            (SELECT COUNT(*) FROM EnrollsIn e WHERE e.Classroom_ID = c.Classroom_ID) AS Enrolled
        FROM Classroom c
        JOIN Person t ON t.PersonID = c.T_ID
        JOIN Person s ON s.PersonID = c.Super_ID
        JOIN Curriculum cu ON cu.Curriculum_ID = c.Curr_ID
        WHERE 1 = 1";

    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function listFor(array $user): array
    {
        $scope = Scope::classroom($user);
        $stmt = $this->db->pdo()->prepare(self::SELECT . $scope["sql"] . " ORDER BY c.Name");
        $stmt->execute($scope["params"]);

        return array_map([self::class, "toClassroom"], $stmt->fetchAll());
    }

    public function find(int $id): ?array
    {
        $stmt = $this->db->pdo()->prepare(self::SELECT . " AND c.Classroom_ID = ?");
        $stmt->execute([$id]);
        $row = $stmt->fetch();

        return $row ? self::toClassroom($row) : null;
    }

    public static function toClassroom(array $row): array
    {
        return [
            "id" => intval($row["Classroom_ID"]),
            "name" => $row["Name"],
            "max_size" => intval($row["MaxSize"]),
            "enrolled_count" => intval($row["Enrolled"]),
            "is_full" => intval($row["Enrolled"]) >= intval($row["MaxSize"]),
            "teacher" => ["id" => intval($row["T_ID"]), "name" => $row["TeacherName"]],
            "supervisor" => ["id" => intval($row["Super_ID"]), "name" => $row["SupervisorName"]],
            "curriculum" => ["id" => intval($row["Curr_ID"]), "name" => $row["CurriculumName"]],
        ];
    }
}
