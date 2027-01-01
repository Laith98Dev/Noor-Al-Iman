<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\NotFound;
use App\Notifications\NotificationFactory;
use App\Repositories\NotificationRepository;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class NotificationController
{
    public function __construct(private readonly NotificationRepository $notifications)
    {
        // NOOP
    }

    public function inbox(Request $request, Response $response): Response
    {
        $id = $request->getAttribute("user")["id"];

        return JsonResponse::ok($response, $this->notifications->inbox($id), 200, ["unread" => $this->notifications->unreadCount($id)]);
    }

    public function read(Request $request, Response $response, array $args): Response
    {
        if (!$this->notifications->markRead($request->getAttribute("user")["id"], intval($args["id"]))) {
            throw new NotFound("Notification not found.");
        }

        return JsonResponse::noContent($response);
    }

    public function readAll(Request $request, Response $response): Response
    {
        $this->notifications->markAllRead($request->getAttribute("user")["id"]);

        return JsonResponse::noContent($response);
    }

    public function push(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->notifications->takePush($request->getAttribute("user")["id"]));
    }

    public function preference(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->preferenceBody($request->getAttribute("user")["id"]));
    }

    public function setPreference(Request $request, Response $response): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), ["channel" => "required|string|in:" . implode(",", NotificationFactory::CHANNELS)]);
        $id = $request->getAttribute("user")["id"];
        $this->notifications->setPreference($id, $in["channel"]);

        return JsonResponse::ok($response, $this->preferenceBody($id));
    }

    private function preferenceBody(int $id): array
    {
        return ["channel" => $this->notifications->preference($id), "channels" => NotificationFactory::CHANNELS];
    }
}
