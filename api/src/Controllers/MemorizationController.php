<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\ValidationFailed;
use App\Repositories\MemorizationRepository;
use App\Support\Access;
use App\Support\JsonResponse;
use App\Support\Surahs;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class MemorizationController
{
    private const RULES = [
        "surah_name" => "required|string",
        "from_verse" => "required|int|min:1",
        "to_verse" => "required|int|min:1",
        "date" => "required|date|not_future",
        "evaluation" => "nullable|in:Weak,Good,Very good,Excellent",
        "notes" => "nullable|string|max:255",
    ];

    public function __construct(
        private readonly MemorizationRepository $memorization,
        private readonly Access $access,
    ) {
        // NOOP
    }

    public function index(Request $request, Response $response, array $args): Response
    {
        $studentId = intval($args["id"]);
        $this->access->assertStudent($request->getAttribute("user"), $studentId);

        return JsonResponse::ok($response, $this->memorization->list($studentId));
    }

    public function store(Request $request, Response $response, array $args): Response
    {
        $studentId = intval($args["id"]);
        $this->access->assertTeacherOfStudent($request->getAttribute("user"), $studentId);
        if (!$this->memorization->isActive($studentId)) {
            throw new ValidationFailed(["student" => "This student is not active."]);
        }
        $in = Validator::validate((array) $request->getParsedBody(), self::RULES);
        $verseCount = Surahs::verses($in["surah_name"]);
        if ($verseCount === null) {
            throw new ValidationFailed(["surah_name" => "This surah is not in our list."]);
        }
        if ($in["to_verse"] < $in["from_verse"]) {
            throw new ValidationFailed(["to_verse" => "Must be at least the from verse."]);
        }
        if ($in["to_verse"] > $verseCount) {
            throw new ValidationFailed(["to_verse" => "Cannot exceed the number of verses in this surah."]);
        }

        return JsonResponse::created($response, $this->memorization->create($studentId, $in));
    }

    public function surahs(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, Surahs::all());
    }
}
