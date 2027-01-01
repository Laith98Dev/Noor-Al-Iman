<?php

declare(strict_types=1);

namespace App\Middleware;

use Psr\Http\Message\ResponseFactoryInterface;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\MiddlewareInterface;
use Psr\Http\Server\RequestHandlerInterface as Handler;

final class CorsMiddleware implements MiddlewareInterface
{
    public function __construct(
        private readonly ResponseFactoryInterface $factory,
        private readonly string $origin,
    ) {
        // NOOP
    }

    public function process(Request $request, Handler $handler): Response
    {
        $res = $request->getMethod() === "OPTIONS"
            ? $this->factory->createResponse(204)
            : $handler->handle($request);

        return $res
            ->withHeader("Access-Control-Allow-Origin", $this->origin)
            ->withHeader("Access-Control-Allow-Headers", "Authorization, Content-Type")
            ->withHeader("Access-Control-Allow-Methods", "GET, POST, PUT, PATCH, DELETE, OPTIONS");
    }
}
