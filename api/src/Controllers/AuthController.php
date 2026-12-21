<?php

declare(strict_types=1);

namespace App\Controllers;

use App\Exceptions\ApiException;
use App\Exceptions\NotFound;
use App\Exceptions\ValidationFailed;
use App\Repositories\AuthRepository;
use App\Support\JsonResponse;
use App\Support\Tokens;
use App\Validation\Validator;
use Psr\Http\Message\ResponseInterface as Response;
use Psr\Http\Message\ServerRequestInterface as Request;

final class AuthController
{
    private const DUMMY_HASH = "\$2y\$10\$pCOoOM04VM5QklZtuUacReMkRdtZgsvLpsUnk5y5juCneMmR0tPcS";

    public function __construct(
        private readonly AuthRepository $auth,
        private readonly Tokens $tokens,
    ) {
        // NOOP
    }

    public function login(Request $request, Response $response): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), [
            "email" => "required|string|email",
            "password" => "required|string",
            "role" => "required|in:admin,teacher,supervisor",
        ]);

        $row = $this->auth->findByEmail($in["email"]);
        if (!password_verify(strval($in["password"]), $row["PasswordHash"] ?? self::DUMMY_HASH) || $row === null || $row["PasswordHash"] === null || $row["role"] !== $in["role"]) {
            throw new ApiException("INVALID_CREDENTIALS", "The email, password or role is not correct.", 401);
        }

        return JsonResponse::ok($response, $this->tokens->issue(intval($row["PersonID"]), $row["role"]) + ["user" => AuthRepository::toUser($row)]);
    }

    public function me(Request $request, Response $response): Response
    {
        $row = $this->auth->findById($request->getAttribute("user")["id"]);
        if ($row === null) {
            throw new NotFound();
        }

        return JsonResponse::ok($response, AuthRepository::toUser($row));
    }

    public function changePassword(Request $request, Response $response): Response
    {
        $in = Validator::validate((array) $request->getParsedBody(), [
            "old_password" => "required|string",
            "new_password" => "required|string|min:6|max:72",
        ]);

        $id = $request->getAttribute("user")["id"];
        $row = $this->auth->findById($id);
        if ($row === null || !password_verify(strval($in["old_password"]), strval($row["PasswordHash"]))) {
            throw new ValidationFailed(["old_password" => "The current password is not correct."]);
        }

        $this->auth->updatePassword($id, password_hash(strval($in["new_password"]), PASSWORD_BCRYPT));

        return JsonResponse::ok($response, ["ok" => true]);
    }
}
