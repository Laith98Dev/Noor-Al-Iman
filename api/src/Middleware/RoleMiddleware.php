<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Exceptions\Forbidden;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\MiddlewareInterface;
use Psr\Http\Server\RequestHandlerInterface as Handler;

final class RoleMiddleware implements MiddlewareInterface
{
    public function __construct(private readonly array $roles)
    {
        // NOOP
    }

    public function process(Request $request, Handler $handler): Response
    {
        $user = $request->getAttribute("user");
        if (!$user || !in_array($user["role"], $this->roles, true)) {
            throw new Forbidden();
        }

        return $handler->handle($request);
    }
}
