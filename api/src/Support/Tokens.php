<?php

declare(strict_types=1);

namespace App\Support;

use App\Config\Settings;
use App\Exceptions\Unauthenticated;
use Firebase\JWT\JWT;
use Firebase\JWT\Key;
use Throwable;

final class Tokens
{
    public function __construct(private readonly Settings $settings)
    {
        // NOOP
    }

    public function issue(int $userId, string $role): array
    {
        $now = time();
        $exp = $now + $this->settings->jwtTtlHours * 3600;
        $token = JWT::encode(["sub" => $userId, "role" => $role, "iat" => $now, "exp" => $exp], $this->settings->jwtSecret, "HS256");

        return ["token" => $token, "expires_at" => gmdate("Y-m-d\\TH:i:s\\Z", $exp)];
    }

    public function decode(string $token): array
    {
        try {
            $payload = JWT::decode($token, new Key($this->settings->jwtSecret, "HS256"));
        } catch (Throwable) {
            throw new Unauthenticated();
        }

        return ["id" => intval($payload->sub), "role" => strval($payload->role)];
    }
}
