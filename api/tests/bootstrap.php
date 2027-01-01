<?php

declare(strict_types=1);

use Dotenv\Dotenv;

require __DIR__ . "/../vendor/autoload.php";

Dotenv::createImmutable(dirname(__DIR__), is_file(dirname(__DIR__) . "/.env.testing") ? ".env.testing" : ".env")->safeLoad();
