<?php

declare(strict_types=1);

namespace App\Middleware;

use App\Exceptions\ApiException;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;
use Psr\Http\Server\MiddlewareInterface;
use Psr\Http\Server\RequestHandlerInterface as Handler;

final class LoginRateLimit implements MiddlewareInterface
{
    private const MAX_FAILS = 5;
    private const WINDOW = 900;

    public function __construct(private readonly string $dir)
    {
        // NOOP
    }

    public function process(Request $request, Handler $handler): Response
    {
        if (!is_dir($this->dir)) {
            @mkdir($this->dir, 0700, true);
        }
        $file = $this->dir . DIRECTORY_SEPARATOR . "login_" . sha1($request->getServerParams()["REMOTE_ADDR"] ?? "unknown") . ".json";
        $now = time();

        $allowed = $this->update($file, function (array $attempts) use ($now): array {
            $attempts = array_values(array_filter($attempts, static fn ($t) => $t > $now - self::WINDOW));
            if (count($attempts) >= self::MAX_FAILS) {
                return [$attempts, false];
            }
            $attempts[] = $now;

            return [$attempts, true];
        });
        if (!$allowed) {
            throw new ApiException("TOO_MANY_ATTEMPTS", "Too many failed logins. Please wait 15 minutes and try again.", 429);
        }

        $response = $handler->handle($request);
        if ($response->getStatusCode() === 200) {
            $this->update($file, static fn (array $attempts): array => [[], true]);
        }

        return $response;
    }

    private function update(string $file, callable $change): bool
    {
        $handle = @fopen($file, "c+");
        if ($handle === false) {
            return true;
        }
        try {
            flock($handle, LOCK_EX);
            [$attempts, $result] = $change(json_decode(strval(stream_get_contents($handle)), true) ?: []);
            ftruncate($handle, 0);
            rewind($handle);
            fwrite($handle, strval(json_encode($attempts)));
            fflush($handle);
            flock($handle, LOCK_UN);
        } finally {
            fclose($handle);
        }

        return $result;
    }
}
