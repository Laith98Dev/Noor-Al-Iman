<?php

declare(strict_types=1);

namespace App;

use App\Config\Settings;
use App\Handlers\ErrorHandler;
use App\Middleware\CorsMiddleware;
use App\Middleware\JsonBodyMiddleware;
use Slim\App;
use Slim\Factory\AppFactory;

final class Bootstrap
{
    public static function create(Settings $settings): App
    {
        // "Today" must be the center's day, not the server's (the VPS runs on UTC).
        date_default_timezone_set($settings->timezone);
        $app = AppFactory::create();
        $services = new Services($settings);

        (require __DIR__ . "/../routes/api.php")($app, $services);

        $app->add(new JsonBodyMiddleware());
        $app->addRoutingMiddleware();
        $app->addErrorMiddleware($settings->env !== "production", false, false)
            ->setDefaultErrorHandler(new ErrorHandler($app->getResponseFactory()));
        $app->add(new CorsMiddleware($app->getResponseFactory(), $settings->corsOrigin));

        return $app;
    }
}
