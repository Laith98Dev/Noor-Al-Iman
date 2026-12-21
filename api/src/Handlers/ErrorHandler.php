<?php

declare(strict_types=1);

namespace App\Handlers;

use App\Exceptions\ApiException;
use App\Support\DbErrors;
use App\Support\JsonResponse;
use PDOException;
use Psr\Http\Message\ResponseFactoryInterface;
use Psr\Http\Message\ResponseInterface;
use Psr\Http\Message\ServerRequestInterface;
use Slim\Exception\HttpMethodNotAllowedException;
use Slim\Exception\HttpNotFoundException;
use Throwable;

final class ErrorHandler
{
    public function __construct(private readonly ResponseFactoryInterface $factory)
    {
        // NOOP
    }

    public function __invoke(
        ServerRequestInterface $request,
        Throwable $e,
        bool $displayErrorDetails,
        bool $logErrors,
        bool $logErrorDetails,
    ): ResponseInterface {
        $res = $this->factory->createResponse();

        if ($e instanceof PDOException) {
            $mapped = DbErrors::map($e);
            if ($mapped !== null) {
                $e = $mapped;
            }
        }

        if ($e instanceof ApiException) {
            return JsonResponse::error($res, $e->errorCode, $e->getMessage(), $e->status, $e->fields);
        }
        if ($e instanceof HttpNotFoundException) {
            return JsonResponse::error($res, "NOT_FOUND", "This address does not exist.", 404);
        }
        if ($e instanceof HttpMethodNotAllowedException) {
            return JsonResponse::error($res, "METHOD_NOT_ALLOWED", "This method is not allowed here.", 405);
        }

        error_log(sprintf("[noor-api] %s: %s in %s:%d", $e::class, $e->getMessage(), $e->getFile(), $e->getLine()));

        return JsonResponse::error($res, "SERVER_ERROR", "Something went wrong. Please try again.", 500);
    }
}
