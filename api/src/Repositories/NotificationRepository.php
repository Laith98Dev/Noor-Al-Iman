<?php

declare(strict_types=1);

namespace App\Repositories;

use App\Config\Database;
use App\Notifications\DeliveryLog;
use App\Notifications\DeliveryResult;
use App\Notifications\Message;
use App\Notifications\NotificationFactory;
use App\Notifications\RecipientDirectory;
use App\Notifications\User;
use Throwable;

final class NotificationRepository implements DeliveryLog, RecipientDirectory
{
    private const USER_SELECT = "SELECT p.PersonID, p.FName, p.LName, p.Email, p.PhoneNumber,
            COALESCE(np.Channel, 'push') AS Channel
        FROM Person p
        LEFT JOIN NotificationPreference np ON np.PersonID = p.PersonID";

    private const AUDIENCE_JOIN = [
        "all" => "WHERE (EXISTS (SELECT 1 FROM Admin a WHERE a.PersonID = p.PersonID)
                     OR EXISTS (SELECT 1 FROM Teacher t WHERE t.PersonID = p.PersonID)
                     OR EXISTS (SELECT 1 FROM Supervisor s WHERE s.PersonID = p.PersonID))",
        "teachers" => "WHERE EXISTS (SELECT 1 FROM Teacher t WHERE t.PersonID = p.PersonID)",
        "supervisors" => "WHERE EXISTS (SELECT 1 FROM Supervisor s WHERE s.PersonID = p.PersonID)",
    ];

    public function __construct(private readonly Database $db)
    {
        // NOOP
    }

    public function forAudience(string $audience, int $exceptId): array
    {
        $stmt = $this->db->pdo()->prepare(self::USER_SELECT . " " . self::AUDIENCE_JOIN[$audience] . " AND p.PersonID <> ? ORDER BY p.PersonID");
        $stmt->execute([$exceptId]);

        return array_map([self::class, "toUser"], $stmt->fetchAll());
    }

    public function supervisorsOfStudent(int $studentId): array
    {
        $stmt = $this->db->pdo()->prepare(self::USER_SELECT . "
            JOIN Classroom c ON c.Super_ID = p.PersonID
            JOIN EnrollsIn e ON e.Classroom_ID = c.Classroom_ID
            WHERE e.S_ID = ?");
        $stmt->execute([$studentId]);

        return array_map([self::class, "toUser"], $stmt->fetchAll());
    }

    public function studentName(int $studentId): string
    {
        $stmt = $this->db->pdo()->prepare("SELECT FName, LName FROM Person WHERE PersonID = ?");
        $stmt->execute([$studentId]);
        $row = $stmt->fetch();

        return $row ? $row["FName"] . " " . $row["LName"] : "a student";
    }

    public function record(User $user, Message $message, DeliveryResult $result, ?int $announcementId): void
    {
        $this->db->pdo()->prepare(
            "INSERT INTO NotificationLog (AN_ID, PersonID, Channel, Status, Destination, Title, Body) VALUES (?, ?, ?, ?, ?, ?, ?)"
        )->execute([$announcementId, $user->id, $result->channel, $result->status, $result->destination, $message->title, $message->body]);
    }

    public function preference(int $personId): string
    {
        $stmt = $this->db->pdo()->prepare("SELECT Channel FROM NotificationPreference WHERE PersonID = ?");
        $stmt->execute([$personId]);

        return strval($stmt->fetchColumn() ?: NotificationFactory::PUSH);
    }

    public function setPreference(int $personId, string $channel): void
    {
        $this->db->pdo()->prepare(
            "INSERT INTO NotificationPreference (PersonID, Channel) VALUES (?, ?) ON DUPLICATE KEY UPDATE Channel = VALUES(Channel)"
        )->execute([$personId, $channel]);
    }

    public function createAnnouncement(string $title, string $body, string $audience, int $createdBy): int
    {
        $pdo = $this->db->pdo();
        $pdo->prepare("INSERT INTO Announcement (Title, Body, Audience, CreatedBy) VALUES (?, ?, ?, ?)")->execute([$title, $body, $audience, $createdBy]);

        return intval($pdo->lastInsertId());
    }

    public function announcements(): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT an.AN_ID, an.Title, an.Body, an.Audience, an.CreatedAt, p.FName, p.LName,
                    COUNT(l.N_ID) AS Total,
                    COALESCE(SUM(l.Channel = 'email' AND l.Status <> 'failed'), 0) AS Email,
                    COALESCE(SUM(l.Channel = 'sms' AND l.Status <> 'failed'), 0) AS Sms,
                    COALESCE(SUM(l.Channel = 'push' AND l.Status <> 'failed'), 0) AS Push,
                    COALESCE(SUM(l.Status = 'failed'), 0) AS Failed,
                    COALESCE(SUM(l.ReadAt IS NOT NULL), 0) AS ReadCount
             FROM Announcement an
             JOIN Person p ON p.PersonID = an.CreatedBy
             LEFT JOIN NotificationLog l ON l.AN_ID = an.AN_ID
             GROUP BY an.AN_ID, an.Title, an.Body, an.Audience, an.CreatedAt, p.FName, p.LName
             ORDER BY an.CreatedAt DESC, an.AN_ID DESC
             LIMIT 50"
        );
        $stmt->execute();

        return array_map([self::class, "toAnnouncement"], $stmt->fetchAll());
    }

    public function announcement(int $id): ?array
    {
        foreach ($this->announcements() as $row) {
            if ($row["id"] === $id) {
                return $row;
            }
        }

        return null;
    }

    public function inbox(int $personId): array
    {
        $stmt = $this->db->pdo()->prepare(
            "SELECT N_ID, AN_ID, Channel, Status, Destination, Title, Body, SentAt, ReadAt
             FROM NotificationLog WHERE PersonID = ? ORDER BY SentAt DESC, N_ID DESC LIMIT 50"
        );
        $stmt->execute([$personId]);

        return array_map([self::class, "toItem"], $stmt->fetchAll());
    }

    public function unreadCount(int $personId): int
    {
        $stmt = $this->db->pdo()->prepare("SELECT COUNT(*) FROM NotificationLog WHERE PersonID = ? AND ReadAt IS NULL");
        $stmt->execute([$personId]);

        return intval($stmt->fetchColumn());
    }

    public function markRead(int $personId, int $id): bool
    {
        $stmt = $this->db->pdo()->prepare("UPDATE NotificationLog SET ReadAt = COALESCE(ReadAt, NOW()) WHERE N_ID = ? AND PersonID = ?");
        $stmt->execute([$id, $personId]);
        if ($stmt->rowCount() > 0) {
            return true;
        }
        $check = $this->db->pdo()->prepare("SELECT 1 FROM NotificationLog WHERE N_ID = ? AND PersonID = ?");
        $check->execute([$id, $personId]);

        return boolval($check->fetchColumn());
    }

    public function markAllRead(int $personId): void
    {
        $this->db->pdo()->prepare("UPDATE NotificationLog SET ReadAt = NOW() WHERE PersonID = ? AND ReadAt IS NULL")->execute([$personId]);
    }

    /** Returns the queued push messages for this person and marks them delivered. */
    public function takePush(int $personId): array
    {
        $pdo = $this->db->pdo();
        $pdo->beginTransaction();
        try {
            $stmt = $pdo->prepare(
                "SELECT N_ID, AN_ID, Channel, Status, Destination, Title, Body, SentAt, ReadAt
                 FROM NotificationLog WHERE PersonID = ? AND Channel = 'push' AND Status = 'queued' ORDER BY N_ID FOR UPDATE"
            );
            $stmt->execute([$personId]);
            $rows = $stmt->fetchAll();
            if ($rows !== []) {
                $ids = array_column($rows, "N_ID");
                $marks = implode(",", array_fill(0, count($ids), "?"));
                $pdo->prepare("UPDATE NotificationLog SET Status = 'delivered' WHERE N_ID IN ($marks)")->execute($ids);
            }
            $pdo->commit();
        } catch (Throwable $e) {
            $pdo->rollBack();
            throw $e;
        }

        return array_map(static fn (array $row): array => ["status" => "delivered"] + self::toItem($row), $rows);
    }

    private static function toUser(array $row): User
    {
        return new User(intval($row["PersonID"]), $row["FName"] . " " . $row["LName"], $row["Email"], $row["PhoneNumber"], $row["Channel"]);
    }

    private static function toItem(array $row): array
    {
        return [
            "id" => intval($row["N_ID"]),
            "announcement_id" => $row["AN_ID"] === null ? null : intval($row["AN_ID"]),
            "channel" => $row["Channel"],
            "status" => $row["Status"],
            "destination" => $row["Destination"],
            "title" => $row["Title"],
            "body" => $row["Body"],
            "sent_at" => $row["SentAt"],
            "is_read" => $row["ReadAt"] !== null,
        ];
    }

    private static function toAnnouncement(array $row): array
    {
        return [
            "id" => intval($row["AN_ID"]),
            "title" => $row["Title"],
            "body" => $row["Body"],
            "audience" => $row["Audience"],
            "created_at" => $row["CreatedAt"],
            "created_by" => $row["FName"] . " " . $row["LName"],
            "delivery" => [
                "total" => intval($row["Total"]),
                "email" => intval($row["Email"]),
                "sms" => intval($row["Sms"]),
                "push" => intval($row["Push"]),
                "failed" => intval($row["Failed"]),
                "read" => intval($row["ReadCount"]),
            ],
        ];
    }
}
