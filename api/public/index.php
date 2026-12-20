<?php

declare(strict_types=1);

use App\Bootstrap;
use App\Config\Settings;
use Dotenv\Dotenv;

require __DIR__ . "/../vendor/autoload.php";

Dotenv::createImmutable(dirname(__DIR__))->safeLoad();

Bootstrap::create(Settings::fromEnv())->run();
