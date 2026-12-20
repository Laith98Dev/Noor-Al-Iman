<?php

declare(strict_types=1);

use App\Controllers\AuthController;
use App\Controllers\DashboardController;
use App\Controllers\HealthController;
use App\Controllers\LookupController;
use App\Controllers\ReportController;
use App\Controllers\StudentController;
use App\Middleware\AuthMiddleware;
use App\Middleware\LoginRateLimit;
use App\Middleware\RoleMiddleware;
use App\Services;
use Slim\App;
use Slim\Routing\RouteCollectorProxy;

return function (App $app, Services $s): void {
    $health = new HealthController($s->db);
    $auth = new AuthController($s->auth, $s->tokens);
    $dashboard = new DashboardController($s->dashboard, $s->classrooms);
    $lookups = new LookupController($s->lookups);
    $students = new StudentController($s->students, $s->access);
    $reports = new ReportController($s->reports);

    $admin = new RoleMiddleware(["admin"]);
    $staff = new RoleMiddleware(["admin", "supervisor"]);

    $app->group("/api", function (RouteCollectorProxy $api) use ($s, $health, $auth, $dashboard, $lookups, $students, $reports, $admin, $staff): void {
        $api->get("/health", [$health, "show"]);
        $api->post("/auth/login", [$auth, "login"])->add(new LoginRateLimit(sys_get_temp_dir() . DIRECTORY_SEPARATOR . "noor_api"));

        $api->group("", function (RouteCollectorProxy $r) use ($auth, $dashboard, $lookups, $students, $reports, $admin, $staff): void {
            $r->get("/auth/me", [$auth, "me"]);
            $r->post("/auth/change-password", [$auth, "changePassword"]);

            $r->get("/dashboard", [$dashboard, "show"]);
            $r->get("/zipcodes/{zip}", [$lookups, "zip"])->add($admin);
            $r->get("/teachers", [$lookups, "teachers"])->add($admin);
            $r->get("/supervisors", [$lookups, "supervisors"])->add($admin);
            $r->get("/curricula", [$lookups, "curricula"]);
            $r->post("/curricula", [$lookups, "createCurriculum"])->add($admin);

            $r->get("/students", [$students, "index"]);
            $r->get("/students/unassigned", [$students, "unassigned"])->add($admin);
            $r->get("/students/{id:[0-9]+}", [$students, "show"]);
            $r->post("/students", [$students, "store"])->add($admin);
            $r->put("/students/{id:[0-9]+}", [$students, "update"])->add($admin);
            $r->patch("/students/{id:[0-9]+}/active", [$students, "setActive"])->add($admin);
            $r->delete("/students/{id:[0-9]+}", [$students, "destroy"])->add($admin);

            $r->get("/reports/attendance-summary", [$reports, "attendanceSummary"])->add($staff);
            $r->get("/reports/students-without-gifts", [$reports, "studentsWithoutGifts"])->add($staff);
            $r->get("/reports/classes-above-average", [$reports, "classesAboveAverage"])->add($staff);
            $r->get("/reports/memorization-count", [$reports, "memorizationCount"])->add($staff);
        })->add(new AuthMiddleware($s->tokens));
    });
};
