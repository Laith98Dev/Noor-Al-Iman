<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use App\Exceptions\Conflict;
use App\Exceptions\NotFound;
use App\Exceptions\ValidationFailed;
use PDO;
use Throwable;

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

    public function create(array $in): int
    {
        $this->validateReferences($in);
        $this->assertNameAvailable($in["name"]);

        $stmt = $this->db->pdo()->prepare(
            "INSERT INTO Classroom (Name, MaxSize, T_ID, Super_ID, Curr_ID) VALUES (?, ?, ?, ?, ?)"
        );
        $stmt->execute([$in["name"], $in["max_size"], $in["teacher_id"], $in["supervisor_id"], $in["curriculum_id"]]);

        return intval($this->db->pdo()->lastInsertId());
    }

    public function update(int $id, array $in): void
    {
        $classroom = $this->find($id);
        if ($classroom === null) {
            throw new NotFound("This classroom was not found.");
        }
        if ($in["max_size"] < $classroom["enrolled_count"]) {
            throw new Conflict("CLASSROOM_FULL", "The maximum size cannot be below the enrolled student count.");
        }
        $this->validateReferences($in);
        $this->assertNameAvailable($in["name"], $id);

        $this->db->pdo()->prepare(
            "UPDATE Classroom SET Name = ?, MaxSize = ?, T_ID = ?, Super_ID = ?, Curr_ID = ? WHERE Classroom_ID = ?"
        )->execute([$in["name"], $in["max_size"], $in["teacher_id"], $in["supervisor_id"], $in["curriculum_id"], $id]);
    }

    public function enroll(int $classroomId, array $studentIds): void
    {
        $classroom = $this->find($classroomId);
        if ($classroom === null) {
            throw new NotFound("This classroom was not found.");
        }
        $uniqueIds = array_values(array_unique($studentIds));
        if (count($uniqueIds) !== count($studentIds)) {
            throw new ValidationFailed(["student_ids" => "Each student may only be listed once."]);
        }
        $placeholders = implode(", ", array_fill(0, count($studentIds), "?"));
        $pdo = $this->db->pdo();
        $students = $pdo->prepare("SELECT PersonID FROM Student WHERE PersonID IN ($placeholders)");
        $students->execute($studentIds);
        if (count($students->fetchAll()) !== count($studentIds)) {
            throw new ValidationFailed(["student_ids" => "One or more students do not exist."]);
        }
        $enrolled = $pdo->prepare("SELECT S_ID FROM EnrollsIn WHERE S_ID IN ($placeholders)");
        $enrolled->execute($studentIds);
        if ($enrolled->fetch()) {
            throw new Conflict("ALREADY_ENROLLED", "One or more students are already enrolled in a classroom.");
        }
        if ($classroom["enrolled_count"] + count($studentIds) > $classroom["max_size"]) {
            throw new Conflict("CLASSROOM_FULL", "This classroom is full.");
        }

        $this->transaction(function (PDO $pdo) use ($classroomId, $studentIds): void {
            $stmt = $pdo->prepare("INSERT INTO EnrollsIn (Classroom_ID, S_ID) VALUES (?, ?)");
            foreach ($studentIds as $studentId) {
                $stmt->execute([$classroomId, $studentId]);
            }
        });
    }

    public function unenroll(int $classroomId, int $studentId): void
    {
        $stmt = $this->db->pdo()->prepare("DELETE FROM EnrollsIn WHERE Classroom_ID = ? AND S_ID = ?");
        $stmt->execute([$classroomId, $studentId]);
        if ($stmt->rowCount() === 0) {
            throw new NotFound("This student is not enrolled in this classroom.");
        }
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

    private function validateReferences(array $in): void
    {
        $fields = [];
        if (!$this->teacherExists($in["teacher_id"])) {
            $fields["teacher_id"] = "This teacher does not exist.";
        }
        if (!$this->supervisorExists($in["supervisor_id"])) {
            $fields["supervisor_id"] = "This supervisor does not exist.";
        }
        if (!$this->curriculumExists($in["curriculum_id"])) {
            $fields["curriculum_id"] = "This curriculum does not exist.";
        }
        if ($fields !== []) {
            throw new ValidationFailed($fields);
        }
    }

    private function teacherExists(int $id): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT 1 FROM Teacher WHERE PersonID = ?");
        $stmt->execute([$id]);

        return boolval($stmt->fetchColumn());
    }

    private function supervisorExists(int $id): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT 1 FROM Supervisor WHERE PersonID = ?");
        $stmt->execute([$id]);

        return boolval($stmt->fetchColumn());
    }

    private function curriculumExists(int $id): bool
    {
        $stmt = $this->db->pdo()->prepare("SELECT 1 FROM Curriculum WHERE Curriculum_ID = ?");
        $stmt->execute([$id]);

        return boolval($stmt->fetchColumn());
    }

    private function assertNameAvailable(string $name, ?int $exceptId = null): void
    {
        $sql = "SELECT 1 FROM Classroom WHERE Name = ?";
        $params = [$name];
        if ($exceptId !== null) {
            $sql .= " AND Classroom_ID <> ?";
            $params[] = $exceptId;
        }
        $stmt = $this->db->pdo()->prepare($sql);
        $stmt->execute($params);
        if ($stmt->fetchColumn()) {
            throw new Conflict("DUPLICATE", "A classroom with this name already exists.");
        }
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
