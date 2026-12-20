<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;

final class AuthRepository
{
    private const SELECT = "SELECT p.PersonID, p.FName, p.LName, p.Email, p.PasswordHash,
            CASE WHEN a.PersonID IS NOT NULL THEN 'admin'
                 WHEN t.PersonID IS NOT NULL THEN 'teacher'
                 WHEN s.PersonID IS NOT NULL THEN 'supervisor' END AS role
        FROM Person p
        LEFT JOIN Admin a ON a.PersonID = p.PersonID
        LEFT JOIN Teacher t ON t.PersonID = p.PersonID
        LEFT JOIN Supervisor s ON s.PersonID = p.PersonID";

    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function findByEmail(string $email): ?array
    {
        $stmt = $this->db->pdo()->prepare(self::SELECT . " WHERE p.Email = ?");
        $stmt->execute([$email]);

        return $stmt->fetch() ?: null;
    }

    public function findById(int $id): ?array
    {
        $stmt = $this->db->pdo()->prepare(self::SELECT . " WHERE p.PersonID = ?");
        $stmt->execute([$id]);

        return $stmt->fetch() ?: null;
    }

    public function updatePassword(int $id, string $hash): void
    {
        $this->db->pdo()->prepare("UPDATE Person SET PasswordHash = ? WHERE PersonID = ?")->execute([$hash, $id]);
    }

    public static function toUser(array $row): array
    {
        return [
            "id" => intval($row["PersonID"]),
            "first_name" => $row["FName"],
            "last_name" => $row["LName"],
            "email" => $row["Email"],
            "role" => $row["role"],
        ];
    }
}
