<?php

declare(strict_types=1);

namespace Tests;

use App\Events\AnnouncementPosted;
use App\Events\EventDispatcher;
use App\Events\EventListener;
use App\Events\GiftGiven;
use App\Notifications\DeliveryLog;
use App\Notifications\DeliveryResult;
use App\Notifications\EmailNotification;
use App\Notifications\Listeners\AnnouncementListener;
use App\Notifications\Listeners\GiftGivenListener;
use App\Notifications\Message;
use App\Notifications\NotificationFactory;
use App\Notifications\NotificationService;
use App\Notifications\PushNotification;
use App\Notifications\RecipientDirectory;
use App\Notifications\SmsNotification;
use App\Notifications\User;
use InvalidArgumentException;
use PHPUnit\Framework\TestCase;

/**
 * Unit tests for the Strategy, Factory and Observer classes. No database needed.
 */
final class NotificationPatternTest extends TestCase
{
    private Message $message;

    protected function setUp(): void
    {
        $this->message = new Message("Eid holiday", "The center is closed on Thursday.");
    }

    public function testEmailIsSimulatedToTheUsersAddress(): void
    {
        $result = (new EmailNotification())->send($this->user("email"), $this->message);

        $this->assertSame("email", $result->channel);
        $this->assertSame(DeliveryResult::SIMULATED, $result->status);
        $this->assertSame("sara@example.com", $result->destination);
        $this->assertStringContainsString("Eid holiday", $result->detail);
    }

    public function testEmailFailsWithoutAnAddress(): void
    {
        $result = (new EmailNotification())->send(new User(1, "No Mail", null, "0791234567", "email"), $this->message);

        $this->assertTrue($result->isFailed());
    }

    public function testSmsIsSimulatedToThePhoneAndShortened(): void
    {
        $long = new Message("Notice", str_repeat("a", 300));
        $result = (new SmsNotification())->send($this->user("sms"), $long);

        $this->assertSame(DeliveryResult::SIMULATED, $result->status);
        $this->assertSame("0791234567", $result->destination);
        $this->assertSame(SmsNotification::MAX_LENGTH, mb_strlen(SmsNotification::shorten($long->title . ": " . $long->body)));
        $this->assertStringEndsWith("...", $result->detail);
    }

    public function testSmsFailsWithoutAPhone(): void
    {
        $result = (new SmsNotification())->send(new User(1, "No Phone", "a@b.jo", null, "sms"), $this->message);

        $this->assertTrue($result->isFailed());
    }

    public function testPushIsQueuedForTheApp(): void
    {
        $result = (new PushNotification())->send($this->user("push"), $this->message);

        $this->assertSame("push", $result->channel);
        $this->assertSame(DeliveryResult::QUEUED, $result->status);
    }

    public function testFactoryCreatesTheRightClass(): void
    {
        $factory = new NotificationFactory();

        $this->assertInstanceOf(EmailNotification::class, $factory->create("email"));
        $this->assertInstanceOf(SmsNotification::class, $factory->create("sms"));
        $this->assertInstanceOf(PushNotification::class, $factory->create("push"));
    }

    public function testFactoryRejectsUnknownChannel(): void
    {
        $this->expectException(InvalidArgumentException::class);

        (new NotificationFactory())->create("fax");
    }

    public function testServiceUsesThePreferredChannelAndFollowsAChange(): void
    {
        $log = new MemoryLog();
        $service = new NotificationService(new NotificationFactory(), $log);

        $this->assertSame("sms", $service->notify($this->user("sms"), $this->message)->channel);
        $this->assertSame("email", $service->notify($this->user("email"), $this->message)->channel);
        $this->assertCount(2, $log->results);
    }

    public function testNotifyAllCountsEachChannelAndFailures(): void
    {
        $service = new NotificationService(new NotificationFactory(), new MemoryLog());
        $summary = $service->notifyAll([
            $this->user("email"),
            $this->user("sms"),
            $this->user("push"),
            new User(9, "No Phone", null, null, "sms"),
        ], $this->message, 5);

        $this->assertSame(["total" => 4, "email" => 1, "sms" => 1, "push" => 1, "failed" => 1], $summary);
    }

    public function testDispatcherCallsOnlyTheMatchingListeners(): void
    {
        $events = new EventDispatcher();
        $seen = new class implements EventListener {
            public array $events = [];

            public function handle(object $event): void
            {
                $this->events[] = $event;
            }
        };
        $events->subscribe(GiftGiven::class, $seen);

        $events->dispatch(new GiftGiven(7, "Mushaf", "Yahya Mansour"));
        $events->dispatch(new AnnouncementPosted(1, "T", "B", "all", 1));

        $this->assertCount(1, $seen->events);
        $this->assertInstanceOf(GiftGiven::class, $seen->events[0]);
    }

    public function testAnnouncementListenerSendsToTheAudience(): void
    {
        $log = new MemoryLog();
        $directory = new FakeDirectory([$this->user("email"), $this->user("push")]);
        $events = new EventDispatcher();
        $events->subscribe(AnnouncementPosted::class, new AnnouncementListener(new NotificationService(new NotificationFactory(), $log), $directory));

        $events->dispatch(new AnnouncementPosted(3, "Eid holiday", "Closed on Thursday.", "teachers", 1));

        $this->assertSame(["teachers", 1], $directory->asked);
        $this->assertSame(["email", "push"], array_map(static fn (array $r): string => $r[2]->channel, $log->results));
        $this->assertSame(3, $log->results[0][3]);
    }

    public function testGiftListenerTellsTheSupervisor(): void
    {
        $log = new MemoryLog();
        $events = new EventDispatcher();
        $events->subscribe(GiftGiven::class, new GiftGivenListener(new NotificationService(new NotificationFactory(), $log), new FakeDirectory([$this->user("push")])));

        $events->dispatch(new GiftGiven(7, "Mushaf", "Yahya Mansour"));

        $this->assertCount(1, $log->results);
        $this->assertSame("Yahya Mansour gave a Mushaf to Ali Test.", $log->results[0][1]->body);
    }

    private function user(string $channel): User
    {
        return new User(2, "Sara Ahmad", "sara@example.com", "0791234567", $channel);
    }
}

final class MemoryLog implements DeliveryLog
{
    /** @var array<int, array{0: User, 1: Message, 2: DeliveryResult, 3: ?int}> */
    public array $results = [];

    public function record(User $user, Message $message, DeliveryResult $result, ?int $announcementId): void
    {
        $this->results[] = [$user, $message, $result, $announcementId];
    }
}

final class FakeDirectory implements RecipientDirectory
{
    public array $asked = [];

    public function __construct(private readonly array $users)
    {
        // NOOP
    }

    public function forAudience(string $audience, int $exceptId): array
    {
        $this->asked = [$audience, $exceptId];

        return $this->users;
    }

    public function supervisorsOfStudent(int $studentId): array
    {
        return $this->users;
    }

    public function studentName(int $studentId): string
    {
        return "Ali Test";
    }
}
