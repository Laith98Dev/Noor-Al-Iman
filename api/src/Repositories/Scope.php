<?php

declare(strict_types=1);

namespace App\Repositories;

final class Scope
{
    /**
     * Row level filter on a Classroom alias for the logged in user.
     * Returns ["sql" => " AND ...", "params" => [...]], empty for admins.
     */
    public static function classroom(array $user, string $alias = "c"): array
    {
        return match ($user["role"]) {
            "teacher" => ["sql" => " AND $alias.T_ID = ?", "params" => [$user["id"]]],
            "supervisor" => ["sql" => " AND $alias.Super_ID = ?", "params" => [$user["id"]]],
            default => ["sql" => "", "params" => []],
        };
    }
}
