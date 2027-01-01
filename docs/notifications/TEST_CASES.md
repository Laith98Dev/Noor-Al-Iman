# Notification Management System: Test Cases

Every test case below is automated. Run them with:

```bash
cd api && vendor/bin/phpunit      # PHP: unit tests and API tests
cd app && flutter test            # Flutter: provider, model and route tests
```

Latest run: **PHP 55 tests pass** (20 for this component), **Flutter 48 tests pass** (12 for this component).

## 1. Unit tests for each notification type (no database)

File: `api/tests/NotificationPatternTest.php`

| ID | Channel | Input | Expected result | Test method |
|---|---|---|---|---|
| TC01 | Email | User with an email address | Status `simulated`, destination is the email, detail contains the title | `testEmailIsSimulatedToTheUsersAddress` |
| TC02 | Email | User with no email address | Status `failed` | `testEmailFailsWithoutAnAddress` |
| TC03 | SMS | User with a phone, 300-character message | Status `simulated`, destination is the phone, text cut to 160 characters ending in "..." | `testSmsIsSimulatedToThePhoneAndShortened` |
| TC04 | SMS | User with no phone | Status `failed` | `testSmsFailsWithoutAPhone` |
| TC05 | Push | Any user | Status `queued` for the app | `testPushIsQueuedForTheApp` |

## 2. Factory, service and observer

File: `api/tests/NotificationPatternTest.php`

| ID | What is tested | Expected result | Test method |
|---|---|---|---|
| TC06 | Factory with `email`, `sms`, `push` | Returns `EmailNotification`, `SmsNotification`, `PushNotification` | `testFactoryCreatesTheRightClass` |
| TC07 | Factory with `fax` | Throws `InvalidArgumentException` | `testFactoryRejectsUnknownChannel` |
| TC08 | Service with a user who prefers SMS, then one who prefers Email | Uses SMS, then Email; both are recorded | `testServiceUsesThePreferredChannelAndFollowsAChange` |
| TC09 | `notifyAll` with Email, SMS, Push and one user missing a phone | Summary `total 4, email 1, sms 1, push 1, failed 1` | `testNotifyAllCountsEachChannelAndFailures` |
| TC10 | Dispatcher with a listener for `GiftGiven` only | The listener gets the gift event but not the announcement event | `testDispatcherCallsOnlyTheMatchingListeners` |
| TC11 | `AnnouncementPosted` event | The listener asks for the right audience, excludes the sender, and sends to each user by their channel | `testAnnouncementListenerSendsToTheAudience` |
| TC12 | `GiftGiven` event | The supervisor gets "Yahya Mansour gave a Mushaf to Ali Test." | `testGiftListenerTellsTheSupervisor` |

## 3. API tests (real database)

File: `api/tests/NotificationApiTest.php`. Each test cleans up its own data.

| ID | Scenario | Expected result | Test method |
|---|---|---|---|
| TC13 | Admin posts to Teachers (teacher2 prefers SMS, the others Push) | 201; `total 3, sms 1, push 2, failed 0` | `testAdminPostsAnnouncementAndEachUserGetsTheirChannel` |
| TC14 | A teacher posts; a supervisor opens the report | 403 for both | `testOnlyAdminCanPost` |
| TC15 | Title too short, empty message, audience `students` | 422 with errors for `title`, `body` and `audience` | `testInvalidAnnouncementIsRejected` |
| TC16 | Teacher opens the inbox and reads the message | Message is first and unread; after reading, the unread count drops by 1 | `testInboxShowsItAndReadingClearsTheBadge` |
| TC17 | Supervisor tries to read a teacher's message | 404 | `testCannotReadSomeoneElsesNotification` |
| TC18 | Teacher's app collects push messages twice | First call returns it as `delivered`; second call does not return it again | `testPushIsDeliveredOnlyOnce` |
| TC19 | Teacher switches to Email, then the admin posts; then tries `fax` | Message is `email`, `simulated`, to `teacher1@nooraliman.jo`; `fax` gives 422 | `testSwitchingPreferenceChangesTheChannel` |
| TC20 | Teacher gives a Mushaf to student 7 | The classroom supervisor's inbox starts with "Gift given ... gave a Mushaf" | `testGivingAGiftNotifiesTheSupervisor` |

## 4. Flutter tests

Files: `app/test/providers/notification_provider_test.dart`, `app/test/data/notification_model_test.dart`, `app/test/core/route_access_test.dart`

| ID | What is tested | Expected result |
|---|---|---|
| TC21 | Inbox with 2 unread and 1 read | `unread` is 2 |
| TC22 | Mark one message as read | `unread` drops by 1 and the API is called once |
| TC23 | A new push message arrives | Shown as a phone notification and as an in-app popup |
| TC24 | The push check fails (no connection) | The old inbox stays and nothing is shown |
| TC25 | User chooses Push | Saved, and the app asks for notification permission |
| TC26 | User chooses SMS | Saved, and no permission is asked |
| TC27 | Admin sends an announcement | It appears first in the list with its delivery counts |
| TC28 | API returns a 422 | Field errors are kept so the form can show them |
| TC29 | Notification JSON | Read correctly, including a missing `announcement_id` |
| TC30 | Announcement JSON | Audience and delivery summary are read correctly |
| TC31 | Unknown channel from the API | Falls back to Push |
| TC32 | Route access | Only the admin opens `/announcements`; every role opens `/notifications` |

## 5. Manual checks in the app

| ID | Steps | Expected result |
|---|---|---|
| M1 | Sign in as `teacher2` (SMS). Admin posts to Teachers. Open the bell. | Message shows "Sent by SMS to 07... (simulated)" |
| M2 | Sign in as `teacher1` (Push) on a phone, leave the app in the background, and have the admin post. | A system notification appears within about 20 seconds |
| M3 | As `teacher1`, give a gift. Sign in as `supervisor1`. | "Gift given" is in the supervisor's inbox |
| M4 | As admin, open Announcements. | Each announcement shows counts per method and how many were read |
