<?php

declare(strict_types=1);

namespace App\Support;

use App\Exceptions\ApiException;
use App\Exceptions\Conflict;
use PDOException;

final class DbErrors
{
    public static function map(PDOException $e): ?ApiException
    {
        $msg = $e->getMessage();

        if (str_contains($msg, "Classroom is full")) {
            return new Conflict("CLASSROOM_FULL", "This classroom is full.");
        }
        if (str_contains($msg, "Cannot delete student with attendance records")) {
            return new Conflict("STUDENT_HAS_ATTENDANCE", "This student has attendance records and cannot be deleted. Mark them inactive instead.");
        }
        if (($e->errorInfo[1] ?? null) === 1062) {
            if (str_contains($msg, "Email")) {
                return new Conflict("EMAIL_TAKEN", "This email is already in use.");
            }
            if (str_contains($msg, "ux_enrolls_student")) {
                return new Conflict("ALREADY_ENROLLED", "This student is already in a classroom.");
            }

            return new Conflict("DUPLICATE", "This record already exists.");
        }

        return null;
    }
}
