<?php

declare(strict_types=1);

namespace Tests;

final class HealthTest extends ApiTestCase
{
    public function testHealthReportsDatabase(): void
    {
        [$status, $json] = $this->call("GET", "/health");

        $this->assertSame(200, $status);
        $this->assertSame(["status" => "ok", "db" => true], $json["data"]);
    }

    public function testUnknownRouteIsJson404(): void
    {
        [$status, $json] = $this->call("GET", "/nope");

        $this->assertSame(404, $status);
        $this->assertSame("NOT_FOUND", $json["error"]["code"]);
    }
}
