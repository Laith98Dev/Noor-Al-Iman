<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Settings;
use PDO;

final class AttendanceTest extends ApiTestCase
{
    private const DATE = "2026-12-19";

    protected function setUp(): void
    {
        parent::setUp();
        $this->deleteTestRecords();
    }

    protected function tearDown(): void
    {
        $this->deleteTestRecords();
        parent::tearDown();
    }

    public function testGetReturnsEveryActiveEnrolledStudent(): void
    {
        [$status, $json] = $this->call("GET", "/classrooms/1/attendance?date=" . self::DATE, null, $this->login("teacher"));

        $this->assertSame(200, $status);
        $this->assertSame(self::DATE, $json["data"]["date"]);
        $this->assertCount(8, $json["data"]["records"]);
        $this->assertNull($json["data"]["records"][0]["status"]);
        $this->assertArrayNotHasKey("last_memorization", $json["data"]["records"][0]["student"]);
        $this->assertArrayNotHasKey("today_status", $json["data"]["records"][0]["student"]);
    }

    public function testTeacherOfAnotherClassCannotSave(): void
    {
        [, $login] = $this->call("POST", "/auth/login", [
            "email" => "teacher2@nooraliman.jo",
            "password" => "teacher123",
            "role" => "teacher",
        ]);
        [$status] = $this->call("PUT", "/classrooms/1/attendance", [
            "date" => self::DATE,
            "records" => [["student_id" => 7, "status" => "Present"]],
        ], $login["data"]["token"]);

        $this->assertSame(403, $status);
    }

    public function testFutureDateAndOtherClassStudentAreRejected(): void
    {
        $token = $this->login("teacher");
        [$futureStatus, $future] = $this->call("PUT", "/classrooms/1/attendance", [
            "date" => date("Y-m-d", strtotime("+2 days")),
            "records" => [["student_id" => 7, "status" => "Present"]],
        ], $token);
        [$studentStatus, $student] = $this->call("PUT", "/classrooms/1/attendance", [
            "date" => self::DATE,
            "records" => [["student_id" => 9, "status" => "Present"]],
        ], $token);

        $this->assertSame(422, $futureStatus);
        $this->assertArrayHasKey("date", $future["error"]["fields"]);
        $this->assertSame(422, $studentStatus);
        $this->assertArrayHasKey("records.0.student_id", $student["error"]["fields"]);
    }

    public function testSaveUpsertsAndStudentHistoryIsNewestFirst(): void
    {
        $token = $this->login("teacher");
        [$status, $saved] = $this->call("PUT", "/classrooms/1/attendance", [
            "date" => self::DATE,
            "records" => [["student_id" => 7, "status" => "Late", "notes" => "Traffic"]],
        ], $token);
        [$resaveStatus, $resaved] = $this->call("PUT", "/classrooms/1/attendance", [
            "date" => self::DATE,
            "records" => [["student_id" => 7, "status" => "Present", "notes" => "Updated"]],
        ], $token);
        [, $history] = $this->call("GET", "/students/7/attendance", null, $token);

        $this->assertSame(200, $status);
        $this->assertSame("Late", $saved["data"]["records"][0]["status"]);
        $this->assertSame(200, $resaveStatus);
        $this->assertSame("Present", $resaved["data"]["records"][0]["status"]);
        $this->assertSame("Updated", $resaved["data"]["records"][0]["notes"]);
        $this->assertSame(self::DATE, $history["data"][0]["date"]);
        $this->assertSame("Present", $history["data"][0]["status"]);
        $this->assertSame(2, $history["data"][0]["teacher_id"]);
    }

    private function deleteTestRecords(): void
    {
        $settings = Settings::fromEnv();
        $pdo = new PDO(
            "mysql:host=" . $settings->dbHost . ";port=" . $settings->dbPort . ";dbname=" . $settings->dbName . ";charset=utf8mb4",
            $settings->dbUser,
            $settings->dbPass,
            [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION],
        );
        $stmt = $pdo->prepare("DELETE FROM Attendance_Record WHERE S_ID = ? AND Date = ?");
        $stmt->execute([7, self::DATE]);
    }
}
