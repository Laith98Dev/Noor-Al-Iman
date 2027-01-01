<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Database;
use App\Config\Settings;

final class GiftTest extends ApiTestCase
{
    private const TYPE_NAME = "PHPUnit Gift Type";

    protected function setUp(): void
    {
        parent::setUp();
        $this->cleanup();
    }

    protected function tearDown(): void
    {
        $this->cleanup();
        parent::tearDown();
    }

    public function testListsGiftTypes(): void
    {
        [$status, $json] = $this->call("GET", "/gift-types", null, $this->login("teacher"));

        $this->assertSame(200, $status);
        $this->assertNotEmpty($json["data"]);
        $this->assertArrayHasKey("name", $json["data"][0]);
        $this->assertArrayHasKey("times_given", $json["data"][0]);
    }

    public function testAdminCreatesTypeAndRejectsDuplicate(): void
    {
        $token = $this->login("admin");
        [$status, $json] = $this->call("POST", "/gift-types", ["name" => self::TYPE_NAME], $token);

        $this->assertSame(201, $status);
        $this->assertSame(["name" => self::TYPE_NAME, "times_given" => 0], $json["data"]);

        [$status, $json] = $this->call("POST", "/gift-types", ["name" => self::TYPE_NAME], $token);

        $this->assertSame(409, $status);
        $this->assertSame("DUPLICATE", $json["error"]["code"]);
    }

    public function testTeacherGivesGiftAndItAppearsFirst(): void
    {
        $admin = $this->login("admin");
        $this->call("POST", "/gift-types", ["name" => self::TYPE_NAME], $admin);
        $token = $this->login("teacher");
        [$status, $json] = $this->call("POST", "/students/7/gifts", [
            "type_name" => self::TYPE_NAME,
            "date" => "2026-12-20",
        ], $token);

        $this->assertSame(201, $status);
        $this->assertSame(self::TYPE_NAME, $json["data"]["gift_name"]);
        $this->assertSame(7, $json["data"]["student_id"]);

        [, $list] = $this->call("GET", "/students/7/gifts", null, $token);
        $this->assertSame($json["data"]["gift_id"], $list["data"][0]["gift_id"]);
    }

    public function testOtherTeacherIsForbiddenAndUnknownTypeIsRejected(): void
    {
        [, $login] = $this->call("POST", "/auth/login", [
            "email" => "teacher2@nooraliman.jo",
            "password" => "teacher123",
            "role" => "teacher",
        ]);
        [$status] = $this->call("POST", "/students/7/gifts", ["type_name" => "Mushaf"], $login["data"]["token"]);
        $this->assertSame(403, $status);

        [$status, $json] = $this->call("POST", "/students/7/gifts", ["type_name" => "Unknown Gift"], $this->login("teacher"));
        $this->assertSame(422, $status);
        $this->assertArrayHasKey("type_name", $json["error"]["fields"]);
    }

    public function testSupervisorCannotGiveGift(): void
    {
        [$status] = $this->call("POST", "/students/7/gifts", ["type_name" => "Mushaf"], $this->login("supervisor"));

        $this->assertSame(403, $status);
    }

    private function cleanup(): void
    {
        $pdo = (new Database(Settings::fromEnv()))->pdo();
        $pdo->prepare("DELETE FROM NotificationLog WHERE Body LIKE ?")->execute(["%" . self::TYPE_NAME . "%"]);
        $pdo->prepare("DELETE FROM Gift WHERE Name = ?")->execute([self::TYPE_NAME]);
        $pdo->prepare("DELETE FROM GiftType WHERE TypeName = ?")->execute([self::TYPE_NAME]);
    }
}
