<?php

declare(strict_types=1);

namespace App\Config;

use DateTimeImmutable;
use DateTimeZone;
use PDO;

final class Database
{
    private ?PDO $pdo = null;

    public function __construct(private readonly Settings $settings)
    {
        // NOOP
    }

    public function pdo(): PDO
    {
        if ($this->pdo === null) {
            $s = $this->settings;
            $this->pdo = new PDO("mysql:host={$s->dbHost};port={$s->dbPort};dbname={$s->dbName};charset=utf8mb4", $s->dbUser, $s->dbPass, [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]);
            // Keep MySQL's CURDATE() and NOW() on the same day as PHP.
            $offset = (new DateTimeImmutable("now", new DateTimeZone($s->timezone)))->format("P");
            $this->pdo->prepare("SET time_zone = ?")->execute([$offset]);
        }

        return $this->pdo;
    }
}
