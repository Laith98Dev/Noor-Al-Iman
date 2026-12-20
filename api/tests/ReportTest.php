<?php

declare(strict_types=1);

namespace Tests;

final class ReportTest extends ApiTestCase
{
    public function testAttendanceSummarySortedByAbsences(): void
    {
        [$status, $json] = $this->call("GET", "/reports/attendance-summary?from=2026-01-01&to=2026-12-31", null, $this->login("admin"));

        $this->assertSame(200, $status);
        $absences = array_column($json["data"], "absent");
        $sorted = $absences;
        rsort($sorted);
        $this->assertSame($sorted, $absences);
    }

    public function testSupervisorOnlySeesOwnClasses(): void
    {
        [, $json] = $this->call("GET", "/reports/students-without-gifts", null, $this->login("supervisor"));

        foreach ($json["data"] as $student) {
            $this->assertContains($student["classroom"]["id"], [1, 2]);
        }
    }

    public function testClassesAboveAverage(): void
    {
        [, $json] = $this->call("GET", "/reports/classes-above-average", null, $this->login("admin"));

        foreach ($json["data"]["classes"] as $class) {
            $this->assertGreaterThan($json["data"]["average"], $class["total_students"]);
        }
    }

    public function testTeacherCannotSeeReports(): void
    {
        [$status] = $this->call("GET", "/reports/memorization-count", null, $this->login("teacher"));

        $this->assertSame(403, $status);
    }
}
