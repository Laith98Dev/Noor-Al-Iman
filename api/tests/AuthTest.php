<?php

declare(strict_types=1);

namespace Tests;

use App\Config\Settings;
use Firebase\JWT\JWT;

final class AuthTest extends ApiTestCase
{
    public function testGoodLogin(): void
    {
        [$status, $json] = $this->call("POST", "/auth/login", ["email" => "admin@nooraliman.jo", "password" => "admin123", "role" => "admin"]);

        $this->assertSame(200, $status);
        $this->assertNotEmpty($json["data"]["token"]);
        $this->assertSame("admin", $json["data"]["user"]["role"]);
    }

    public function testWrongPassword(): void
    {
        [$status, $json] = $this->call("POST", "/auth/login", ["email" => "admin@nooraliman.jo", "password" => "wrong", "role" => "admin"]);

        $this->assertSame(401, $status);
        $this->assertSame("INVALID_CREDENTIALS", $json["error"]["code"]);
    }

    public function testWrongRole(): void
    {
        [$status, $json] = $this->call("POST", "/auth/login", ["email" => "teacher1@nooraliman.jo", "password" => "teacher123", "role" => "admin"]);

        $this->assertSame(401, $status);
        $this->assertSame("INVALID_CREDENTIALS", $json["error"]["code"]);
    }

    public function testExpiredToken(): void
    {
        $token = JWT::encode(["sub" => 1, "role" => "admin", "iat" => time() - 7200, "exp" => time() - 3600], Settings::fromEnv()->jwtSecret, "HS256");
        [$status, $json] = $this->call("GET", "/auth/me", null, $token);

        $this->assertSame(401, $status);
        $this->assertSame("UNAUTHENTICATED", $json["error"]["code"]);
    }

    public function testMeReturnsUser(): void
    {
        [$status, $json] = $this->call("GET", "/auth/me", null, $this->login("teacher"));

        $this->assertSame(200, $status);
        $this->assertSame("teacher1@nooraliman.jo", $json["data"]["email"]);
    }

    public function testTeacherCannotUseAdminRoutes(): void
    {
        [$status] = $this->call("GET", "/teachers", null, $this->login("teacher"));

        $this->assertSame(403, $status);
    }
}
