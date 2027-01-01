<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Config\Database;
use App\Support\JsonResponse;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Throwable;

final class HealthController
{
    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function show(Request $request, Response $response): Response
    {
        try {
            $ok = intval($this->db->pdo()->query("SELECT 1")->fetchColumn()) === 1;
        } catch (Throwable $e) {
            error_log("[noor-api] health: " . $e->getMessage());
            $ok = false;
        }

        return JsonResponse::ok($response, ["status" => $ok ? "ok" : "degraded", "db" => $ok], $ok ? 200 : 503);
    }
}
