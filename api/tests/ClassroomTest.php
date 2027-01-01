<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Database;
use App\Config\Settings;

final class ClassroomTest extends ApiTestCase
{
    private array $classroomIds = [];
    private array $studentIds = [];

    protected function tearDown(): void
    {
        $pdo = (new Database(Settings::fromEnv()))->pdo();
        foreach ($this->studentIds as $id) {
            $pdo->prepare("DELETE FROM EnrollsIn WHERE S_ID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM Student WHERE PersonID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM Person WHERE PersonID = ?")->execute([$id]);
        }
        foreach ($this->classroomIds as $id) {
            $pdo->prepare("DELETE FROM Classroom WHERE Classroom_ID = ?")->execute([$id]);
        }
        parent::tearDown();
    }

    public function testTeacherSeesOnlyOwnClassrooms(): void
    {
        [, $json] = $this->call("GET", "/classrooms", null, $this->login("teacher"));

        $this->assertSame([1, 4], array_column($json["data"], "id"));
    }

    public function testSupervisorCannotSeeAnotherSupervisorsClassroom(): void
    {
        [$status, $json] = $this->call("GET", "/classrooms/3", null, $this->login("supervisor"));

        $this->assertSame(403, $status);
        $this->assertSame("FORBIDDEN", $json["error"]["code"]);
    }

    public function testCreateUpdateAndDuplicateName(): void
    {
        $token = $this->login("admin");
        [$status, $json] = $this->call("POST", "/classrooms", $this->classroomBody("Class Test A"), $token);
        $this->assertSame(201, $status);
        $id = $json["data"]["id"];
        $this->classroomIds[] = $id;

        [, $json] = $this->call("PUT", "/classrooms/" . $id, $this->classroomBody("Class Test B", 12), $token);
        $this->assertSame("Class Test B", $json["data"]["name"]);
        $this->assertSame(12, $json["data"]["max_size"]);

        [$status, $json] = $this->call("POST", "/classrooms", $this->classroomBody("Class Test B"), $token);
        $this->assertSame(409, $status);
        $this->assertSame("DUPLICATE", $json["error"]["code"]);
    }

    public function testMaxSizeBelowEnrolledCountIsRejected(): void
    {
        [$status, $json] = $this->call("PUT", "/classrooms/1", $this->classroomBody("1A", 7), $this->login("admin"));

        $this->assertSame(409, $status);
        $this->assertSame("CLASSROOM_FULL", $json["error"]["code"]);
    }

    public function testEnrollAndUnenrollRoundTrip(): void
    {
        $token = $this->login("admin");
        $studentId = $this->createStudent($token, "Round");

        [$status, $json] = $this->call("POST", "/classrooms/1/students", ["student_ids" => [$studentId]], $token);
        $this->assertSame(200, $status);
        $this->assertSame(9, $json["data"]["enrolled_count"]);

        [$status] = $this->call("DELETE", "/classrooms/1/students/" . $studentId, null, $token);
        $this->assertSame(204, $status);

        [$status] = $this->call("DELETE", "/students/" . $studentId, null, $token);
        $this->assertSame(204, $status);
        $this->studentIds = array_values(array_diff($this->studentIds, [$studentId]));
    }

    public function testEnrollIntoFullClassroomIsRejected(): void
    {
        $token = $this->login("admin");
        [$status, $json] = $this->call("POST", "/classrooms", $this->classroomBody("Full Test", 1), $token);
        $this->assertSame(201, $status);
        $classroomId = $json["data"]["id"];
        $this->classroomIds[] = $classroomId;
        $firstStudent = $this->createStudent($token, "First");
        $secondStudent = $this->createStudent($token, "Second");

        [$status] = $this->call("POST", "/classrooms/" . $classroomId . "/students", ["student_ids" => [$firstStudent]], $token);
        $this->assertSame(200, $status);
        [$status, $json] = $this->call("POST", "/classrooms/" . $classroomId . "/students", ["student_ids" => [$secondStudent]], $token);
        $this->assertSame(409, $status);
        $this->assertSame("CLASSROOM_FULL", $json["error"]["code"]);
    }

    private function classroomBody(string $name, int $maxSize = 10): array
    {
        return ["name" => $name, "max_size" => $maxSize, "teacher_id" => 2, "supervisor_id" => 5, "curriculum_id" => 1];
    }

    private function createStudent(string $token, string $firstName): int
    {
        [$status, $json] = $this->call("POST", "/students", ["first_name" => $firstName, "last_name" => "Classroom", "zip_code" => "11110"], $token);
        $this->assertSame(201, $status);
        $id = $json["data"]["id"];
        $this->studentIds[] = $id;

        return $id;
    }
}
