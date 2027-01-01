<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Exceptions\BadRequest;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\MiddlewareInterface;
use Psr\Http\Server\RequestHandlerInterface as Handler;

final class JsonBodyMiddleware implements MiddlewareInterface
{
    public function process(Request $request, Handler $handler): Response
    {
        $raw = trim(strval($request->getBody()));
        if ($raw !== "") {
            $data = json_decode($raw, true);
            if (!is_array($data)) {
                throw new BadRequest();
            }
            $request = $request->withParsedBody($data);
        }

        return $handler->handle($request);
    }
}
