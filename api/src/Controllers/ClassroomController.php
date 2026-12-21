<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\ValidationFailed;
use App\Repositories\ClassroomRepository;
use App\Repositories\StudentRepository;
use App\Support\Access;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class ClassroomController
{
    private const RULES = [
        "name" => "required|string|max:20",
        "max_size" => "required|int|between:1,50",
        "teacher_id" => "required|int",
        "supervisor_id" => "required|int",
        "curriculum_id" => "required|int",
    ];

    public function __construct(
        private readonly ClassroomRepository $classrooms,
        private readonly StudentRepository $students,
        private readonly Access $access,
    ) {
        // NOOP
    }

    public function index(Request $request, Response $response): Response
    {
        return JsonResponse::ok($response, $this->classrooms->listFor($request->getAttribute("user")));
    }

    public function show(Request $request, Response $response, array $args): Response
    {
        $id = intval($args["id"]);
        $this->access->assertClassroom($request->getAttribute("user"), $id);

        return JsonResponse::ok($response, $this->classrooms->find($id));
    }

    public function store(Request $request, Response $response): Response
    {
        $id = $this->classrooms->create(Validator::validate((array) $request->getParsedBody(), self::RULES));

        return JsonResponse::created($response, $this->classrooms->find($id));
    }

    public function update(Request $request, Response $response, array $args): Response
    {
        $id = intval($args["id"]);
        $this->classrooms->update($id, Validator::validate((array) $request->getParsedBody(), self::RULES));

        return JsonResponse::ok($response, $this->classrooms->find($id));
    }

    public function students(Request $request, Response $response, array $args): Response
    {
        $id = intval($args["id"]);
        $this->access->assertClassroom($request->getAttribute("user"), $id);
        $list = $this->students->list($request->getAttribute("user"), null, $id);

        return JsonResponse::ok($response, $list, 200, ["total" => count($list)]);
    }

    public function enroll(Request $request, Response $response, array $args): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), ["student_ids" => "required|array|min:1"]);
        foreach ($in["student_ids"] as $studentId) {
            if (!is_int($studentId)) {
                throw new ValidationFailed(["student_ids" => "Every student ID must be a whole number."]);
            }
        }
        $id = intval($args["id"]);
        $this->classrooms->enroll($id, $in["student_ids"]);

        return JsonResponse::ok($response, $this->classrooms->find($id));
    }

    public function unenroll(Request $request, Response $response, array $args): Response
    {
        $this->classrooms->unenroll(intval($args["id"]), intval($args["studentId"]));

        return JsonResponse::noContent($response);
    }
}
