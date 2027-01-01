<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\NotFound;
use App\Repositories\StudentRepository;
use App\Support\Access;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class StudentController
{
    private const RULES = [
        "first_name" => "required|string|min:2|max:50",
        "last_name" => "required|string|min:2|max:50",
        "birth_date" => "nullable|date|past",
        "gender" => "nullable|in:Male,Female",
        "phone" => ["nullable", "string", "regex:/^07[789]\\d{7}$/"],
        "street" => "nullable|string|max:100",
        "zip_code" => "required|string|max:10",
        "classroom_id" => "nullable|int",
    ];

    public function __construct(
        private readonly StudentRepository $students,
        private readonly Access $access,
    ) {
        // NOOP
    }

    public function index(Request $request, Response $response): Response
    {
        $q = $request->getQueryParams();
        $list = $this->students->list(
            $request->getAttribute("user"),
            isset($q["search"]) ? trim(strval($q["search"])) : null,
            isset($q["classroom_id"]) && $q["classroom_id"] !== "" ? intval($q["classroom_id"]) : null,
            isset($q["active"]) && $q["active"] !== "" ? filter_var($q["active"], FILTER_VALIDATE_BOOLEAN) : null,
        );

        return JsonResponse::ok($response, $list, 200, ["total" => count($list)]);
    }

    public function unassigned(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->students->unassigned());
    }

    public function show(Request $request, Response $response, array $args): Response
    {
        $id = intval($args["id"]);
        $this->access->assertStudent($request->getAttribute("user"), $id);

        return JsonResponse::ok($response, $this->students->find($id));
    }

    public function store(Request $request, Response $response): Response
    {
        $id = $this->students->create(Validator::validate((array) $request->getParsedBody(), self::RULES));

        return JsonResponse::created($response, $this->students->find($id));
    }

    public function update(Request $request, Response $response, array $args): Response
    {
        $id = $this->mustExist($args);
        $this->students->update($id, Validator::validate((array) $request->getParsedBody(), self::RULES));

        return JsonResponse::ok($response, $this->students->find($id));
    }

    public function setActive(Request $request, Response $response, array $args): Response
    {
        $id = $this->mustExist($args);
        $in = Validator::validate((array) $request->getParsedBody(), ["is_active" => "required|bool"]);
        $this->students->setActive($id, $in["is_active"]);

        return JsonResponse::ok($response, $this->students->find($id));
    }

    public function destroy(Request $request, Response $response, array $args): Response
    {
        $this->students->delete($this->mustExist($args));

        return JsonResponse::noContent($response);
    }

    private function mustExist(array $args): int
    {
        $id = intval($args["id"]);
        if (!$this->students->exists($id)) {
            throw new NotFound("This student was not found.");
        }

        return $id;
    }
}
