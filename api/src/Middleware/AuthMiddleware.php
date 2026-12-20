<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Exceptions\Unauthenticated;
use App\Support\Tokens;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\MiddlewareInterface;
use Psr\Http\Server\RequestHandlerInterface as Handler;

final class AuthMiddleware implements MiddlewareInterface
{
    public function __construct(private readonly Tokens $tokens)
    {
        // NOOP
    }

    public function process(Request $request, Handler $handler): Response
    {
        $header = $request->getHeaderLine("Authorization");
        if (!preg_match("/^Bearer\\s+(\\S+)\$/i", $header, $m)) {
            throw new Unauthenticated();
        }

        return $handler->handle($request->withAttribute("user", $this->tokens->decode($m[1])));
    }
}
