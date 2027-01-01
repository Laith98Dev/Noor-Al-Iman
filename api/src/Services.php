<?php

declare(strict_types=1);

namespace App;

use App\Config\Database;
use App\Config\Settings;
use App\Events\AnnouncementPosted;
use App\Events\EventDispatcher;
use App\Events\GiftGiven;
use App\Notifications\Listeners\AnnouncementListener;
use App\Notifications\Listeners\GiftGivenListener;
use App\Notifications\NotificationFactory;
use App\Notifications\NotificationService;
use App\Repositories\AccessRepository;
use App\Repositories\AttendanceRepository;
use App\Repositories\AuthRepository;
use App\Repositories\ClassroomRepository;
use App\Repositories\DashboardRepository;
use App\Repositories\GiftRepository;
use App\Repositories\LookupRepository;
use App\Repositories\MemorizationRepository;
use App\Repositories\NotificationRepository;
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
    public readonly NotificationRepository $notifications;
    public readonly EventDispatcher $events;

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
        $this->notifications = new NotificationRepository($this->db);

        $notifier = new NotificationService(new NotificationFactory(), $this->notifications);
        $this->events = new EventDispatcher();
        $this->events->subscribe(AnnouncementPosted::class, new AnnouncementListener($notifier, $this->notifications));
        $this->events->subscribe(GiftGiven::class, new GiftGivenListener($notifier, $this->notifications));
    }
}
