<?php

declare(strict_types=1);

namespace App\Support;

use Psr\Http\Message\ResponseInterface as Response;

final class JsonResponse
{
    public static function ok(Response $res, mixed $data, int $status = 200, ?array $meta = null): Response
    {
        $body = ["data" => $data];
        if ($meta !== null) {
            $body["meta"] = $meta;
        }

        return self::write($res, $body, $status);
    }

    public static function created(Response $res, mixed $data): Response
    {
        return self::ok($res, $data, 201);
    }

    public static function noContent(Response $res): Response
    {
        return $res->withStatus(204);
    }

    public static function error(Response $res, string $code, string $message, int $status, array $fields = []): Response
    {
        $error = ["code" => $code, "message" => $message];
        if ($fields !== []) {
            $error["fields"] = $fields;
        }

        return self::write($res, ["error" => $error], $status);
    }

    private static function write(Response $res, array $body, int $status): Response
    {
        $res->getBody()->write(strval(json_encode($body, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES)));

        return $res->withHeader("Content-Type", "application/json")->withStatus($status);
    }
}
