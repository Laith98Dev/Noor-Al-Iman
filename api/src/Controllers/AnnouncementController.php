<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Events\AnnouncementPosted;
use App\Events\EventDispatcher;
use App\Repositories\NotificationRepository;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class AnnouncementController
{
    private const RULES = [
        "title" => "required|string|min:3|max:100",
        "body" => "required|string|min:3|max:1000",
        "audience" => "required|string|in:all,teachers,supervisors",
    ];

    public function __construct(
        private readonly NotificationRepository $notifications,
        private readonly EventDispatcher $events,
    ) {
        // NOOP
    }

    public function index(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->notifications->announcements());
    }

    public function store(Request $request, Response $response): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), self::RULES);
        $user = $request->getAttribute("user");
        $id = $this->notifications->createAnnouncement($in["title"], $in["body"], $in["audience"], $user["id"]);
        $this->events->dispatch(new AnnouncementPosted($id, $in["title"], $in["body"], $in["audience"], $user["id"]));

        return JsonResponse::created($response, $this->notifications->announcement($id));
    }
}
