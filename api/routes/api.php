<?php

declare(strict_types=1);

use App\Controllers\AnnouncementController;
use App\Controllers\AuthController;
use App\Controllers\AttendanceController;
use App\Controllers\ClassroomController;
use App\Controllers\DashboardController;
use App\Controllers\GiftController;
use App\Controllers\HealthController;
use App\Controllers\LookupController;
use App\Controllers\MemorizationController;
use App\Controllers\NotificationController;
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
    $attendance = new AttendanceController($s->attendance, $s->access);
    $dashboard = new DashboardController($s->dashboard, $s->classrooms);
    $lookups = new LookupController($s->lookups);
    $gifts = new GiftController($s->gifts, $s->access, $s->events);
    $memorization = new MemorizationController($s->memorization, $s->access);
    $students = new StudentController($s->students, $s->access);
    $classrooms = new ClassroomController($s->classrooms, $s->students, $s->access);
    $reports = new ReportController($s->reports);
    $announcements = new AnnouncementController($s->notifications, $s->events);
    $notifications = new NotificationController($s->notifications);

    $admin = new RoleMiddleware(["admin"]);
    $staff = new RoleMiddleware(["admin", "supervisor"]);

    $app->group("/api", function (RouteCollectorProxy $api) use ($s, $health, $auth, $attendance, $dashboard, $lookups, $gifts, $memorization, $students, $classrooms, $reports, $announcements, $notifications, $admin, $staff): void {
        $api->get("/health", [$health, "show"]);
        $api->post("/auth/login", [$auth, "login"])->add(new LoginRateLimit(sys_get_temp_dir() . DIRECTORY_SEPARATOR . "noor_api"));

        $api->group("", function (RouteCollectorProxy $r) use ($auth, $attendance, $dashboard, $lookups, $gifts, $memorization, $students, $classrooms, $reports, $announcements, $notifications, $admin, $staff): void {
            $r->get("/auth/me", [$auth, "me"]);
            $r->post("/auth/change-password", [$auth, "changePassword"]);

            $r->get("/dashboard", [$dashboard, "show"]);
            $r->get("/zipcodes/{zip}", [$lookups, "zip"])->add($admin);
            $r->get("/teachers", [$lookups, "teachers"])->add($admin);
            $r->get("/supervisors", [$lookups, "supervisors"])->add($admin);
            $r->get("/curricula", [$lookups, "curricula"]);
            $r->post("/curricula", [$lookups, "createCurriculum"])->add($admin);
            $r->get("/surahs", [$memorization, "surahs"]);
            $r->get("/gift-types", [$gifts, "types"]);
            $r->post("/gift-types", [$gifts, "createType"])->add($admin);

            $r->get("/students", [$students, "index"]);
            $r->get("/students/unassigned", [$students, "unassigned"])->add($admin);
            $r->get("/students/{id:[0-9]+}/attendance", [$attendance, "studentHistory"]);
            $r->get("/students/{id:[0-9]+}/memorization", [$memorization, "index"]);
            $r->post("/students/{id:[0-9]+}/memorization", [$memorization, "store"]);
            $r->get("/students/{id:[0-9]+}/gifts", [$gifts, "index"]);
            $r->post("/students/{id:[0-9]+}/gifts", [$gifts, "store"]);
            $r->get("/students/{id:[0-9]+}", [$students, "show"]);
            $r->post("/students", [$students, "store"])->add($admin);
            $r->put("/students/{id:[0-9]+}", [$students, "update"])->add($admin);
            $r->patch("/students/{id:[0-9]+}/active", [$students, "setActive"])->add($admin);
            $r->delete("/students/{id:[0-9]+}", [$students, "destroy"])->add($admin);

            $r->get("/classrooms", [$classrooms, "index"]);
            $r->get("/classrooms/{id:[0-9]+}", [$classrooms, "show"]);
            $r->post("/classrooms", [$classrooms, "store"])->add($admin);
            $r->put("/classrooms/{id:[0-9]+}", [$classrooms, "update"])->add($admin);
            $r->get("/classrooms/{id:[0-9]+}/students", [$classrooms, "students"]);
            $r->post("/classrooms/{id:[0-9]+}/students", [$classrooms, "enroll"])->add($admin);
            $r->delete("/classrooms/{id:[0-9]+}/students/{studentId:[0-9]+}", [$classrooms, "unenroll"])->add($admin);
            $r->get("/classrooms/{id:[0-9]+}/attendance", [$attendance, "index"]);
            $r->put("/classrooms/{id:[0-9]+}/attendance", [$attendance, "save"]);

            $r->get("/reports/attendance-summary", [$reports, "attendanceSummary"])->add($staff);
            $r->get("/reports/students-without-gifts", [$reports, "studentsWithoutGifts"])->add($staff);
            $r->get("/reports/classes-above-average", [$reports, "classesAboveAverage"])->add($staff);
            $r->get("/reports/memorization-count", [$reports, "memorizationCount"])->add($staff);

            $r->get("/announcements", [$announcements, "index"])->add($admin);
            $r->post("/announcements", [$announcements, "store"])->add($admin);
            $r->get("/notifications", [$notifications, "inbox"]);
            $r->get("/notifications/push", [$notifications, "push"]);
            $r->post("/notifications/read-all", [$notifications, "readAll"]);
            $r->post("/notifications/{id:[0-9]+}/read", [$notifications, "read"]);
            $r->get("/notifications/preference", [$notifications, "preference"]);
            $r->put("/notifications/preference", [$notifications, "setPreference"]);
        })->add(new AuthMiddleware($s->tokens));
    });
};
