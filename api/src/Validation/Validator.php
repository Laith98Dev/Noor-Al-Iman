<?php

declare(strict_types=1);

namespace App\Validation;

use App\Exceptions\ValidationFailed;
use DateTimeImmutable;

/**
 * Rules per field, as "required|int|between:1,50" or as an array (needed for regex).
 * Supported: required, nullable, string, int, bool, array, date, past, not_future,
 * email, min:n, max:n (length for strings, value for ints), between:a,b, in:a,b,c, regex:/.../
 */
final class Validator
{
    public static function validate(array $data, array $rules): array
    {
        $errors = [];
        $clean = [];

        foreach ($rules as $field => $fieldRules) {
            $fieldRules = is_array($fieldRules) ? $fieldRules : explode("|", $fieldRules);
            $present = array_key_exists($field, $data) && $data[$field] !== null && $data[$field] !== "";

            if (!$present) {
                if (in_array("required", $fieldRules, true)) {
                    $errors[$field] = "This field is required.";
                } elseif (array_key_exists($field, $data)) {
                    $clean[$field] = null;
                }
                continue;
            }

            $value = $data[$field];
            if (is_string($value)) {
                $value = trim($value);
            }

            $error = null;
            foreach ($fieldRules as $rule) {
                [$name, $arg] = array_pad(explode(":", $rule, 2), 2, null);
                $error = self::check($name, $arg, $value);
                if ($error !== null) {
                    break;
                }
                if ($name === "int") {
                    $value = intval($value);
                }
            }

            if ($error !== null) {
                $errors[$field] = $error;
            } else {
                $clean[$field] = $value;
            }
        }

        if ($errors !== []) {
            throw new ValidationFailed($errors);
        }

        return $clean;
    }

    private static function check(string $name, ?string $arg, mixed $value): ?string
    {
        switch ($name) {
            case "required":
            case "nullable":
                return null;
            case "string":
                return is_string($value) ? null : "Must be text.";
            case "int":
                return (is_int($value) || (is_string($value) && preg_match("/^-?\\d+\$/", $value))) ? null : "Must be a whole number.";
            case "bool":
                return is_bool($value) ? null : "Must be true or false.";
            case "array":
                return is_array($value) ? null : "Must be a list.";
            case "email":
                return filter_var($value, FILTER_VALIDATE_EMAIL) ? null : "Must be a valid email.";
            case "date":
                return self::toDate($value) !== null ? null : "Must be a valid date.";
            case "past":
                return self::toDate($value) < new DateTimeImmutable("today") ? null : "Must be in the past.";
            case "not_future":
                return self::toDate($value) <= new DateTimeImmutable("today") ? null : "Cannot be in the future.";
            case "min":
                return self::size($value) >= intval($arg) ? null : (is_string($value) ? "Must be at least $arg characters." : "Must be at least $arg.");
            case "max":
                return self::size($value) <= intval($arg) ? null : (is_string($value) ? "Must be at most $arg characters." : "Must be at most $arg.");
            case "between":
                [$lo, $hi] = array_map("intval", explode(",", strval($arg)));
                return (intval($value) >= $lo && intval($value) <= $hi) ? null : "Must be between $lo and $hi.";
            case "in":
                return in_array(strval($value), explode(",", strval($arg)), true) ? null : "Must be one of: " . str_replace(",", ", ", strval($arg)) . ".";
            case "regex":
                return (is_string($value) && preg_match(strval($arg), $value)) ? null : "Has the wrong format.";
        }

        return null;
    }

    private static function size(mixed $value): int
    {
        if (is_string($value)) {
            return mb_strlen($value);
        }
        if (is_array($value)) {
            return count($value);
        }

        return intval($value);
    }

    public static function toDate(mixed $value): ?DateTimeImmutable
    {
        if (!is_string($value)) {
            return null;
        }
        $d = DateTimeImmutable::createFromFormat("!Y-m-d", $value);

        return ($d && $d->format("Y-m-d") === $value) ? $d : null;
    }
}
