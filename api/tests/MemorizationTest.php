<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Database;
use App\Config\Settings;
use App\Support\Surahs;

final class MemorizationTest extends ApiTestCase
{
    private int $createdMId = 0;

    protected function tearDown(): void
    {
        if ($this->createdMId > 0) {
            $pdo = (new Database(Settings::fromEnv()))->pdo();
            $pdo->prepare("DELETE FROM Memorization_Record WHERE M_ID = ? AND S_ID = 7")->execute([$this->createdMId]);
        }

        parent::tearDown();
    }

    public function testSurahsHaveStandardTotal(): void
    {
        $this->assertCount(114, Surahs::ALL);
        $this->assertSame(6236, array_sum(Surahs::ALL));
    }

    public function testTeacherCanAddAndListMemorization(): void
    {
        $token = $this->login("teacher");
        [, $before] = $this->call("GET", "/students/7/memorization", null, $token);
        $previousMax = $before["data"] === [] ? 0 : max(array_column($before["data"], "m_id"));
        [$status, $json] = $this->call("POST", "/students/7/memorization", [
            "surah_name" => "Al-Fatihah",
            "from_verse" => 1,
            "to_verse" => 7,
            "date" => "2026-12-20",
            "evaluation" => "Excellent",
            "notes" => "PHPUnit cleanup",
        ], $token);

        $this->assertSame(201, $status);
        $this->assertSame($previousMax + 1, $json["data"]["m_id"]);
        $this->assertSame(7, $json["data"]["verses_count"]);
        $this->createdMId = $json["data"]["m_id"];

        [, $list] = $this->call("GET", "/students/7/memorization", null, $token);
        $this->assertSame($this->createdMId, $list["data"][0]["m_id"]);
    }

    public function testOtherTeacherIsForbidden(): void
    {
        [, $json] = $this->call("POST", "/auth/login", [
            "email" => "teacher2@nooraliman.jo",
            "password" => "teacher123",
            "role" => "teacher",
        ]);
        [$status] = $this->call("POST", "/students/7/memorization", [
            "surah_name" => "Al-Fatihah", "from_verse" => 1, "to_verse" => 7, "date" => "2026-12-20",
        ], $json["data"]["token"]);

        $this->assertSame(403, $status);
    }

    public function testRejectsOutOfRangeVerseAndFutureDate(): void
    {
        $token = $this->login("teacher");
        [$status] = $this->call("POST", "/students/7/memorization", [
            "surah_name" => "Al-Fatihah", "from_verse" => 1, "to_verse" => 8, "date" => "2026-12-20",
        ], $token);
        $this->assertSame(422, $status);

        [$status] = $this->call("POST", "/students/7/memorization", [
            "surah_name" => "Al-Fatihah", "from_verse" => 1, "to_verse" => 7, "date" => "2099-01-01",
        ], $token);
        $this->assertSame(422, $status);
    }
}
