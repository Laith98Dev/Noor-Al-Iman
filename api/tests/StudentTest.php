<?php

declare(strict_types=1);

namespace Tests;

final class StudentTest extends ApiTestCase
{
    public function testTeacherOnlySeesOwnStudents(): void
    {
        $token = $this->login("teacher");
        [, $json] = $this->call("GET", "/students", null, $token);
        foreach ($json["data"] as $student) {
            $this->assertContains($student["classroom"]["id"], [1, 4]);
        }

        [$status] = $this->call("GET", "/students/9", null, $token);
        $this->assertSame(403, $status);
    }

    public function testValidation(): void
    {
        [$status, $json] = $this->call("POST", "/students", ["first_name" => "A", "zip_code" => "11110", "phone" => "123"], $this->login("admin"));

        $this->assertSame(422, $status);
        $this->assertArrayHasKey("first_name", $json["error"]["fields"]);
        $this->assertArrayHasKey("last_name", $json["error"]["fields"]);
        $this->assertArrayHasKey("phone", $json["error"]["fields"]);
    }

    public function testCannotDeleteStudentWithAttendance(): void
    {
        [$status, $json] = $this->call("DELETE", "/students/7", null, $this->login("admin"));

        $this->assertSame(409, $status);
        $this->assertSame("STUDENT_HAS_ATTENDANCE", $json["error"]["code"]);
    }

    public function testCreateMoveAndDelete(): void
    {
        $token = $this->login("admin");
        [$status, $json] = $this->call("POST", "/students", ["first_name" => "Unit", "last_name" => "Test", "zip_code" => "11110", "classroom_id" => 4], $token);
        $this->assertSame(201, $status);
        $id = $json["data"]["id"];
        $this->assertSame(4, $json["data"]["classroom"]["id"]);

        [, $json] = $this->call("PUT", "/students/" . $id, ["first_name" => "Unit", "last_name" => "Test", "zip_code" => "11110", "classroom_id" => 1], $token);
        $this->assertSame(1, $json["data"]["classroom"]["id"]);

        [$status] = $this->call("DELETE", "/students/" . $id, null, $token);
        $this->assertSame(204, $status);
    }
}
