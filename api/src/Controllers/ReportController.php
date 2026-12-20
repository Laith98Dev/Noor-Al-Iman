<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\ValidationFailed;
use App\Repositories\ReportRepository;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class ReportController
{
    public function __construct(private readonly ReportRepository $reports)
    {
        // NOOP
    }

    public function attendanceSummary(Request $request, Response $response): Response
    {
        [$from, $to] = self::period($request);

        return JsonResponse::ok($response, $this->reports->attendanceSummary($request->getAttribute("user"), $from, $to));
    }

    public function studentsWithoutGifts(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->reports->studentsWithoutGifts($request->getAttribute("user")));
    }

    public function classesAboveAverage(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->reports->classesAboveAverage($request->getAttribute("user")));
    }

    public function memorizationCount(Request $request, Response $response): Response
    {
        [$from, $to] = self::period($request);

        return JsonResponse::ok($response, ["count" => $this->reports->memorizationCount($request->getAttribute("user"), $from, $to)]);
    }

    private static function period(Request $request): array
    {
        $in = Validator::validate($request->getQueryParams(), ["from" => "nullable|date", "to" => "nullable|date"]);
        $from = $in["from"] ?? date("Y-m-01");
        $to = $in["to"] ?? date("Y-m-t");
        if ($from > $to) {
            throw new ValidationFailed(["from" => "The start date must be before the end date."]);
        }

        return [$from, $to];
    }
}
