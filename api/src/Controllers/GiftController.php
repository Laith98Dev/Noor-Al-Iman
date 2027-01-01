<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Events\EventDispatcher;
use App\Events\GiftGiven;
use App\Exceptions\Conflict;
use App\Exceptions\ValidationFailed;
use App\Repositories\GiftRepository;
use App\Support\Access;
use App\Support\JsonResponse;
use App\Validation\Validator;
use DateTimeImmutable;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class GiftController
{
    private const TYPE_RULES = ["name" => "required|string|min:2|max:50"];
    private const GIFT_RULES = ["type_name" => "required|string|min:2|max:50", "date" => "nullable|date|not_future"];

    public function __construct(
        private readonly GiftRepository $gifts,
        private readonly Access $access,
        private readonly EventDispatcher $events,
    ) {
        // NOOP
    }

    public function types(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->gifts->types());
    }

    public function createType(Request $request, Response $response): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), self::TYPE_RULES);
        if ($this->gifts->typeExists($in["name"])) {
            throw new Conflict("DUPLICATE", "This gift type already exists.");
        }

        return JsonResponse::created($response, $this->gifts->createType($in["name"]));
    }

    public function index(Request $request, Response $response, array $args): Response
    {
        $studentId = intval($args["id"]);
        $this->access->assertStudent($request->getAttribute("user"), $studentId);

        return JsonResponse::ok($response, $this->gifts->list($studentId));
    }

    public function store(Request $request, Response $response, array $args): Response
    {
        $studentId = intval($args["id"]);
        $user = $request->getAttribute("user");
        $this->access->assertTeacherOfStudent($user, $studentId);
        $in = Validator::validate((array) $request->getParsedBody(), self::GIFT_RULES);
        if (!$this->gifts->typeExists($in["type_name"])) {
            throw new ValidationFailed(["type_name" => "This gift type does not exist."]);
        }
        if (!$this->gifts->isActive($studentId)) {
            throw new ValidationFailed(["student" => "This student is not active."]);
        }
        $date = $in["date"] ?? (new DateTimeImmutable("today"))->format("Y-m-d");

        $gift = $this->gifts->create($studentId, $user["id"], $in["type_name"], $date);
        $this->events->dispatch(new GiftGiven($studentId, $gift["gift_name"], $gift["teacher"]["name"]));

        return JsonResponse::created($response, $gift);
    }
}
