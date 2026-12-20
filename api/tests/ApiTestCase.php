<?php

declare(strict_types=1);

namespace Tests;

use App\Bootstrap;
use App\Config\Settings;
use PHPUnit\Framework\TestCase;
use Slim\App;
use Slim\Psr7\Factory\ServerRequestFactory;

abstract class ApiTestCase extends TestCase
{
    protected static ?App $app = null;

    protected function app(): App
    {
        return self::$app ??= Bootstrap::create(Settings::fromEnv());
    }

    protected function call(string $method, string $path, ?array $body = null, ?string $token = null): array
    {
        $request = (new ServerRequestFactory())->createServerRequest($method, "/api" . $path, ["REMOTE_ADDR" => "10.0.0." . random_int(1, 250)])
            ->withHeader("Content-Type", "application/json");
        if ($token !== null) {
            $request = $request->withHeader("Authorization", "Bearer " . $token);
        }
        if ($body !== null) {
            $request->getBody()->write(strval(json_encode($body)));
        }
        $response = $this->app()->handle($request);

        return [$response->getStatusCode(), json_decode(strval($response->getBody()), true)];
    }

    protected function login(string $role): string
    {
        $accounts = [
            "admin" => ["admin@nooraliman.jo", "admin123"],
            "teacher" => ["teacher1@nooraliman.jo", "teacher123"],
            "supervisor" => ["supervisor1@nooraliman.jo", "super123"],
        ];
        [, $json] = $this->call("POST", "/auth/login", ["email" => $accounts[$role][0], "password" => $accounts[$role][1], "role" => $role]);

        return $json["data"]["token"];
    }
}
