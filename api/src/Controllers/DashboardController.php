<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Repositories\ClassroomRepository;
use App\Repositories\DashboardRepository;
use App\Support\JsonResponse;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class DashboardController
{
    public function __construct(
        private readonly DashboardRepository $dashboard,
        private readonly ClassroomRepository $classrooms,
    ) {
        // NOOP
    }

    public function show(Request $request, Response $response): Response
    {
        $user = $request->getAttribute("user");

        if ($user["role"] === "admin") {
            return JsonResponse::ok($response, $this->dashboard->adminTotals());
        }
        if ($user["role"] === "teacher") {
            return JsonResponse::ok($response, [
                "classrooms" => $this->classrooms->listFor($user),
                "today_marked" => $this->dashboard->teacherMarkedToday($user["id"]),
            ]);
        }

        $rates = $this->dashboard->weekRates($user["id"]);

        return JsonResponse::ok($response, [
            "classrooms" => array_map(
                static fn (array $c) => $c + ["attendance_rate_week" => $rates[$c["id"]] ?? null],
                $this->classrooms->listFor($user)
            ),
            "needs_attention" => $this->dashboard->needsAttention($user["id"]),
        ]);
    }
}
