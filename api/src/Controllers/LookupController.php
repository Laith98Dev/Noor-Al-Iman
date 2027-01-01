<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\NotFound;
use App\Repositories\LookupRepository;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class LookupController
{
    public function __construct(private readonly LookupRepository $lookups)
    {
        // NOOP
    }

    public function zip(Request $request, Response $response, array $args): Response
    {
        $zip = $this->lookups->zip(strval($args["zip"]));
        if ($zip === null) {
            throw new NotFound("This zip code is not in our list.");
        }

        return JsonResponse::ok($response, $zip);
    }

    public function teachers(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->lookups->staff("Teacher"));
    }

    public function supervisors(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->lookups->staff("Supervisor"));
    }

    public function curricula(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->lookups->curricula());
    }

    public function createCurriculum(Request $request, Response $response): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), ["name" => "required|string|min:2|max:100"]);

        return JsonResponse::created($response, $this->lookups->createCurriculum($in["name"]));
    }
}
