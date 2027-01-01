<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Database;
use App\Config\Settings;

final class TimezoneTest extends ApiTestCase
{
    public function testApiUsesTheCentersTimezone(): void
    {
        $this->app();

        $this->assertSame("Asia/Amman", date_default_timezone_get());
    }

    public function testDatabaseTodayMatchesPhpToday(): void
    {
        $this->app();
        $pdo = (new Database(Settings::fromEnv()))->pdo();

        $this->assertSame(date("Y-m-d"), $pdo->query("SELECT CURDATE()")->fetchColumn());
    }

    public function testTodayIsAcceptedForProgress(): void
    {
        [$status, $json] = $this->call("POST", "/students/7/memorization", [
            "surah_name" => "An-Nasr",
            "from_verse" => 1,
            "to_verse" => 3,
            "date" => date("Y-m-d"),
        ], $this->login("teacher"));

        $this->assertSame(201, $status, json_encode($json));
        $pdo = (new Database(Settings::fromEnv()))->pdo();
        $pdo->prepare("DELETE FROM Memorization_Record WHERE S_ID = 7 AND M_ID = ?")->execute([$json["data"]["m_id"]]);
    }
}
