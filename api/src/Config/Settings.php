<?php

declare(strict_types=1);

namespace App\Config;

final class Settings
{
    public function __construct(
        public readonly string $env,
        public readonly string $dbHost,
        public readonly int $dbPort,
        public readonly string $dbName,
        public readonly string $dbUser,
        public readonly string $dbPass,
        public readonly string $jwtSecret,
        public readonly int $jwtTtlHours,
        public readonly string $corsOrigin,
        public readonly string $timezone = "Asia/Amman",
    ) {
        // NOOP
    }

    public static function fromEnv(): self
    {
        $get = static fn (string $key, string $default = ""): string =>
            strval($_ENV[$key] ?? $_SERVER[$key] ?? getenv($key) ?: $default);

        return new self(
            env: $get("APP_ENV", "production"),
            dbHost: $get("DB_HOST", "127.0.0.1"),
            dbPort: intval($get("DB_PORT", "3306")),
            dbName: $get("DB_NAME", "noor_al_iman"),
            dbUser: $get("DB_USER", "root"),
            dbPass: $get("DB_PASS"),
            jwtSecret: $get("JWT_SECRET"),
            jwtTtlHours: intval($get("JWT_TTL_HOURS", "12")),
            corsOrigin: $get("CORS_ORIGIN", "*"),
            timezone: $get("APP_TIMEZONE", "Asia/Amman"),
        );
    }
}
