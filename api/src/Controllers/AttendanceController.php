<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\ValidationFailed;
use App\Repositories\AttendanceRepository;
use App\Support\Access;
use App\Support\JsonResponse;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class AttendanceController
{
    public function __construct(
        private readonly AttendanceRepository $attendance,
        private readonly Access $access,
    ) {
        // NOOP
    }

    public function index(Request $request, Response $response, array $args): Response
    {
        $classroomId = intval($args["id"]);
        $this->access->assertClassroom($request->getAttribute("user"), $classroomId);
        $query = Validator::validate($request->getQueryParams(), ["date" => "required|date"]);

        return JsonResponse::ok($response, [
            "date" => $query["date"],
            "records" => $this->attendance->classroomRecords($classroomId, $query["date"]),
        ]);
    }

    public function save(Request $request, Response $response, array $args): Response
    {
        $classroomId = intval($args["id"]);
        $this->access->assertTeacherOfClassroom($request->getAttribute("user"), $classroomId, true);
        $input = Validator::validate((array) $request->getParsedBody(), [
            "date" => "required|date|not_future",
            "records" => "required|array|min:1",
        ]);
        $records = $this->validateRecords($classroomId, $input["records"]);
        $this->attendance->save($classroomId, $input["date"], $records);

        return JsonResponse::ok($response, [
            "date" => $input["date"],
            "records" => $this->attendance->classroomRecords($classroomId, $input["date"]),
        ]);
    }

    public function studentHistory(Request $request, Response $response, array $args): Response
    {
        $studentId = intval($args["id"]);
        $this->access->assertStudent($request->getAttribute("user"), $studentId);
        $query = Validator::validate($request->getQueryParams(), [
            "from" => "nullable|date",
            "to" => "nullable|date",
        ]);

        return JsonResponse::ok($response, $this->attendance->history($studentId, $query["from"] ?? null, $query["to"] ?? null));
    }

    private function validateRecords(int $classroomId, array $records): array
    {
        $errors = [];
        $clean = [];
        foreach ($records as $index => $record) {
            if (!is_array($record)) {
                $errors["records." . $index] = "Must be an object.";
                continue;
            }
            try {
                $value = Validator::validate($record, [
                    "student_id" => "required|int",
                    "status" => "required|in:Present,Absent,Late",
                    "notes" => "nullable|string|max:255",
                ]);
            } catch (ValidationFailed $e) {
                foreach ($e->fields as $field => $message) {
                    $errors["records." . $index . "." . $field] = $message;
                }
                continue;
            }
            if (!$this->attendance->isActiveStudentEnrolled($classroomId, $value["student_id"])) {
                $errors["records." . $index . ".student_id"] = "This student is not active in this classroom.";
                continue;
            }
            $clean[] = [
                "student_id" => $value["student_id"],
                "status" => $value["status"],
                "notes" => $value["notes"] ?? null,
            ];
        }
        if ($errors !== []) {
            throw new ValidationFailed($errors);
        }

        return $clean;
    }
}
