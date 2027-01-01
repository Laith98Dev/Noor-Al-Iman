<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Database;
use App\Config\Settings;
use PDO;

final class NotificationApiTest extends ApiTestCase
{
    private const PREFIX = "PHPUnit announcement";
    private const TEACHER_ID = 2;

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

    public function testAdminPostsAnnouncementAndEachUserGetsTheirChannel(): void
    {
        [$status, $json] = $this->call("POST", "/announcements", [
            "title" => self::PREFIX,
            "body" => "The center is closed on Thursday.",
            "audience" => "teachers",
        ], $this->login("admin"));

        $this->assertSame(201, $status);
        $delivery = $json["data"]["delivery"];
        $this->assertSame(3, $delivery["total"]);
        $this->assertSame(1, $delivery["sms"]);
        $this->assertSame(2, $delivery["push"]);
        $this->assertSame(0, $delivery["failed"]);
    }

    public function testOnlyAdminCanPost(): void
    {
        [$status] = $this->call("POST", "/announcements", ["title" => self::PREFIX, "body" => "Hello all", "audience" => "all"], $this->login("teacher"));
        $this->assertSame(403, $status);

        [$status] = $this->call("GET", "/announcements", null, $this->login("supervisor"));
        $this->assertSame(403, $status);
    }

    public function testInvalidAnnouncementIsRejected(): void
    {
        [$status, $json] = $this->call("POST", "/announcements", ["title" => "Hi", "body" => "", "audience" => "students"], $this->login("admin"));

        $this->assertSame(422, $status);
        $this->assertSame(["title", "body", "audience"], array_keys($json["error"]["fields"]));
    }

    public function testInboxShowsItAndReadingClearsTheBadge(): void
    {
        $this->post("teachers");
        $token = $this->login("teacher");

        [$status, $json] = $this->call("GET", "/notifications", null, $token);
        $this->assertSame(200, $status);
        $item = $json["data"][0];
        $this->assertSame(self::PREFIX, $item["title"]);
        $this->assertFalse($item["is_read"]);
        $unread = $json["meta"]["unread"];

        [$status] = $this->call("POST", "/notifications/" . $item["id"] . "/read", null, $token);
        $this->assertSame(204, $status);
        [, $json] = $this->call("GET", "/notifications", null, $token);
        $this->assertSame($unread - 1, $json["meta"]["unread"]);
    }

    public function testCannotReadSomeoneElsesNotification(): void
    {
        $this->post("teachers");
        [, $json] = $this->call("GET", "/notifications", null, $this->login("teacher"));

        [$status] = $this->call("POST", "/notifications/" . $json["data"][0]["id"] . "/read", null, $this->login("supervisor"));
        $this->assertSame(404, $status);
    }

    public function testPushIsDeliveredOnlyOnce(): void
    {
        $this->post("teachers");
        $token = $this->login("teacher");

        [$status, $json] = $this->call("GET", "/notifications/push", null, $token);
        $this->assertSame(200, $status);
        $titles = array_column($json["data"], "title");
        $this->assertContains(self::PREFIX, $titles);
        $this->assertSame("delivered", $json["data"][0]["status"]);

        [, $json] = $this->call("GET", "/notifications/push", null, $token);
        $this->assertNotContains(self::PREFIX, array_column($json["data"], "title"));
    }

    public function testSwitchingPreferenceChangesTheChannel(): void
    {
        $token = $this->login("teacher");
        [$status, $json] = $this->call("PUT", "/notifications/preference", ["channel" => "email"], $token);
        $this->assertSame(200, $status);
        $this->assertSame("email", $json["data"]["channel"]);
        $this->assertSame(["email", "sms", "push"], $json["data"]["channels"]);

        $this->post("teachers");
        [, $json] = $this->call("GET", "/notifications", null, $token);
        $this->assertSame("email", $json["data"][0]["channel"]);
        $this->assertSame("simulated", $json["data"][0]["status"]);
        $this->assertSame("teacher1@nooraliman.jo", $json["data"][0]["destination"]);

        [$status] = $this->call("PUT", "/notifications/preference", ["channel" => "fax"], $token);
        $this->assertSame(422, $status);
    }

    public function testGivingAGiftNotifiesTheSupervisor(): void
    {
        $this->call("POST", "/students/7/gifts", ["type_name" => "Mushaf", "date" => date("Y-m-d")], $this->login("teacher"));

        [, $json] = $this->call("GET", "/notifications", null, $this->login("supervisor"));
        $this->assertSame("Gift given", $json["data"][0]["title"]);
        $this->assertStringContainsString("gave a Mushaf", $json["data"][0]["body"]);
    }

    private function post(string $audience): void
    {
        $this->call("POST", "/announcements", ["title" => self::PREFIX, "body" => "Test message body.", "audience" => $audience], $this->login("admin"));
    }

    private function cleanup(): void
    {
        $pdo = (new Database(Settings::fromEnv()))->pdo();
        $pdo->prepare("DELETE FROM Announcement WHERE Title = ?")->execute([self::PREFIX]);
        $pdo->prepare("DELETE FROM NotificationPreference WHERE PersonID = ?")->execute([self::TEACHER_ID]);
        $this->removeTestGifts($pdo);
    }

    private function removeTestGifts(PDO $pdo): void
    {
        $today = date("Y-m-d");
        $stmt = $pdo->prepare("SELECT g.G_ID FROM Gift g JOIN TakenGift tg ON tg.G_ID = g.G_ID WHERE tg.S_ID = 7 AND tg.Date = ? AND g.G_ID > 15");
        $stmt->execute([$today]);
        foreach ($stmt->fetchAll(PDO::FETCH_COLUMN) as $id) {
            $pdo->prepare("DELETE FROM TakenGift WHERE G_ID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM GiveGift WHERE G_ID = ?")->execute([$id]);
            $pdo->prepare("DELETE FROM Gift WHERE G_ID = ?")->execute([$id]);
        }
        $pdo->prepare("DELETE FROM NotificationLog WHERE Title = 'Gift given' AND Body LIKE '%gave a Mushaf%' AND AN_ID IS NULL")->execute();
    }
}
