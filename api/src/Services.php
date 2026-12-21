<?php

declare(strict_types=1);

namespace App;

use App\Config\Database;
use App\Config\Settings;
use App\Repositories\AccessRepository;
use App\Repositories\AttendanceRepository;
use App\Repositories\AuthRepository;
use App\Repositories\ClassroomRepository;
use App\Repositories\DashboardRepository;
use App\Repositories\GiftRepository;
use App\Repositories\LookupRepository;
use App\Repositories\MemorizationRepository;
use App\Repositories\ReportRepository;
use App\Repositories\StudentRepository;
use App\Support\Access;
use App\Support\Tokens;

final class Services
{
    public readonly Database $db;
    public readonly Tokens $tokens;
    public readonly Access $access;
    public readonly AuthRepository $auth;
    public readonly AttendanceRepository $attendance;
    public readonly ClassroomRepository $classrooms;
    public readonly DashboardRepository $dashboard;
    public readonly GiftRepository $gifts;
    public readonly LookupRepository $lookups;
    public readonly MemorizationRepository $memorization;
    public readonly ReportRepository $reports;
    public readonly StudentRepository $students;

    public function __construct(public readonly Settings $settings)
    {
        $this->db = new Database($settings);
        $this->tokens = new Tokens($settings);
        $this->access = new Access(new AccessRepository($this->db));
        $this->auth = new AuthRepository($this->db);
        $this->attendance = new AttendanceRepository($this->db);
        $this->classrooms = new ClassroomRepository($this->db);
        $this->dashboard = new DashboardRepository($this->db);
        $this->gifts = new GiftRepository($this->db);
        $this->lookups = new LookupRepository($this->db);
        $this->memorization = new MemorizationRepository($this->db);
        $this->reports = new ReportRepository($this->db);
        $this->students = new StudentRepository($this->db);
    }
}
