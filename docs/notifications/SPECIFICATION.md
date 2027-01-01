# Notification Management System: Software Specification

**Project:** Notification Management System, built as one component of Noor Al-Iman (a Quran memorization center app).
**Team:** Adam Alrefa'e, Laith Al Haddad, Yousef Hassan.
**Diagrams:** [`Notification System.drawio`](Notification%20System.drawio) (open it in draw.io or diagrams.net). It has five pages: class diagram, use case diagram, two sequence diagrams and the database tables.
**Related documents:** [Use case scenarios](USE_CASES.md), [Test cases](TEST_CASES.md).

## 1. Purpose

The center's staff need to receive announcements and alerts. Each person picks how they want to be notified: **Email**, **SMS** or **Push**. The system must send every message through each person's chosen method, and it must be possible to add or switch a method without changing the code that sends messages.

The project shows three design patterns working together:

| Pattern | Problem it solves here |
|---|---|
| **Strategy** | Email, SMS and Push send in different ways, but the sender treats them all the same. |
| **Factory** | The code that sends never creates `EmailNotification` or `SmsNotification` directly. It asks the factory for "the channel this user prefers". |
| **Observer** | Parts of the app raise events (an announcement was posted, a gift was given). Listeners react and send notifications, so the code that raised the event does not know about notifications at all. |

## 2. Scope

**In scope**
- The admin writes an announcement and sends it to everyone, to all teachers, or to all supervisors.
- Every staff member chooses their notification method in their profile.
- Each person receives the message by their chosen method, and also sees it in an in-app inbox with an unread badge.
- When a teacher gives a gift to a student, the supervisor of that student's classroom is notified automatically.
- The admin sees a delivery report for each announcement: how many by each method, how many failed, how many were read.

**Out of scope**
- Real email and SMS. These need a mail server and paid SMS credits, so both are **simulated**: the system records exactly what it would send, and to which address or phone number.
- Push messages when the app is fully closed. That needs Firebase Cloud Messaging. Push here works while the app is running (in the foreground or the background), without Firebase.

## 3. Users

| Role | What they do in this component |
|---|---|
| Admin | Posts announcements, sees delivery reports, chooses their own method |
| Teacher | Receives announcements, chooses their method, gives gifts (which triggers a notification) |
| Supervisor | Receives announcements and gift notifications for their classrooms, chooses their method |

## 4. Functional requirements

| ID | Requirement |
|---|---|
| FR1 | The admin can post an announcement with a title (3 to 100 characters), a message (3 to 1000 characters) and an audience (`all`, `teachers` or `supervisors`). |
| FR2 | The announcement is sent to every staff member in the audience except the sender. |
| FR3 | Each person receives it by their preferred channel. People with no saved choice get Push. |
| FR4 | Every person can view and change their preferred channel. Only `email`, `sms` and `push` are accepted. |
| FR5 | Email to a person with no email address, or SMS to a person with no phone number, is recorded as **failed**, and the other recipients are not affected. |
| FR6 | An SMS is at most 160 characters. Longer text is shortened and ends with "...". |
| FR7 | Push messages wait in a queue. The app collects them every 20 seconds, shows them as system notifications, and each message is delivered only once. |
| FR8 | Every message also appears in the person's inbox, newest first, with read and unread state. A person can only read their own messages. |
| FR9 | When a teacher gives a gift, the supervisor of the student's classroom gets a "Gift given" notification. |
| FR10 | Only the admin can post announcements or see the delivery report. |

## 5. Non-functional requirements

- **Open for extension:** adding a new channel (for example WhatsApp) needs one new class that implements `Notification`, one line in `NotificationFactory`, and the new value in the database ENUM. `NotificationService` does not change.
- **Security:** every endpoint needs a valid login token. Role checks run on the server.
- **Reliability:** one failed recipient never stops the others. A failed background check in the app is retried on the next check.
- **Testability:** the pattern classes run without a database. Unit tests use an in-memory `DeliveryLog` and a fake `RecipientDirectory`.

## 6. Design

### 6.1 Architecture

```
Flutter app  --HTTPS + JSON-->  PHP API (Slim 4)  -->  MySQL
  inbox, bell, method picker      AnnouncementController, NotificationController
  phone notifications             EventDispatcher -> Listeners -> NotificationService
                                  NotificationFactory -> Email / SMS / Push
```

The patterns live in the API (`api/src/Notifications` and `api/src/Events`), because sending is the server's job. The Flutter app shows the inbox, lets the user choose a method, and turns queued push messages into phone notifications.

### 6.2 Classes (see the class diagram page)

| Class | Pattern role | File |
|---|---|---|
| `Notification` (interface) | Strategy interface: `send(user, message): DeliveryResult` | `api/src/Notifications/Notification.php` |
| `EmailNotification`, `SmsNotification`, `PushNotification` | Concrete strategies | `api/src/Notifications/*Notification.php` |
| `NotificationFactory` | Factory: `create(channel): Notification` | `api/src/Notifications/NotificationFactory.php` |
| `NotificationService` | Context: uses the factory and calls `send()` | `api/src/Notifications/NotificationService.php` |
| `User` | The recipient, with `preferredChannel` | `api/src/Notifications/User.php` |
| `Message`, `DeliveryResult` | What is sent, and what happened | `api/src/Notifications/` |
| `EventDispatcher` | Observer subject: `subscribe()`, `dispatch()` | `api/src/Events/EventDispatcher.php` |
| `EventListener` (interface) | Observer interface: `handle(event)` | `api/src/Events/EventListener.php` |
| `AnnouncementListener`, `GiftGivenListener` | Concrete observers | `api/src/Notifications/Listeners/` |
| `AnnouncementPosted`, `GiftGiven` | Events | `api/src/Events/` |
| `DeliveryLog`, `RecipientDirectory` (interfaces) | Keep the pattern classes free of SQL | `api/src/Notifications/` |
| `NotificationRepository` | Implements both interfaces with MySQL | `api/src/Repositories/NotificationRepository.php` |

The listeners are registered once, in `api/src/Services.php`:

```php
$notifier = new NotificationService(new NotificationFactory(), $this->notifications);
$this->events = new EventDispatcher();
$this->events->subscribe(AnnouncementPosted::class, new AnnouncementListener($notifier, $this->notifications));
$this->events->subscribe(GiftGiven::class, new GiftGivenListener($notifier, $this->notifications));
```

### 6.3 How the example scenario runs

1. A teacher chooses **SMS** in their profile. `PUT /api/notifications/preference` saves `sms`.
2. The admin posts an announcement. `AnnouncementController` saves it and dispatches `AnnouncementPosted`.
3. `AnnouncementListener` gets the audience and calls `NotificationService::notifyAll()`.
4. For this teacher, the service calls `NotificationFactory::create("sms")` and gets an `SmsNotification`, then calls `send()`.
5. The result (`simulated`, sent to `07xxxxxxxx`) is recorded in `NotificationLog`.
6. Later the teacher switches to **Email**. The next announcement goes through `EmailNotification`. No code changed: only the saved preference.

### 6.4 Database

Three new tables (see the "Database Tables" page). The rest of the Noor Al-Iman schema is unchanged.

| Table | Purpose |
|---|---|
| `NotificationPreference` | One row per person who chose a channel (default `push`) |
| `Announcement` | Title, message, audience, sender, time |
| `NotificationLog` | One row per message per person: channel, status (`simulated`, `queued`, `delivered`, `failed`), destination, read time |

### 6.5 API endpoints

All need a login token (`Authorization: Bearer ...`).

| Method and path | Who | What it does |
|---|---|---|
| `POST /api/announcements` | Admin | Post an announcement. Returns it with the delivery summary. |
| `GET /api/announcements` | Admin | List sent announcements with delivery counts. |
| `GET /api/notifications` | Everyone | My inbox, newest first. `meta.unread` has the unread count. |
| `GET /api/notifications/push` | Everyone | My queued push messages; marks them delivered. |
| `POST /api/notifications/{id}/read` | Everyone | Mark one of my messages as read (404 if it is not mine). |
| `POST /api/notifications/read-all` | Everyone | Mark all my messages as read. |
| `GET /api/notifications/preference` | Everyone | My channel and the allowed channels. |
| `PUT /api/notifications/preference` | Everyone | Change my channel: `{"channel": "email" \| "sms" \| "push"}`. |

### 6.6 Flutter app

| Screen or part | What it does |
|---|---|
| Bell on each home screen | Shows the unread count and opens the inbox |
| Inbox (`/notifications`) | All my messages; tap one to read it and see how it was delivered |
| Notification method (Profile) | Choose Email, SMS or Push |
| Announcements (`/announcements`, admin) | Sent announcements with delivery counts |
| New announcement (`/announcements/new`, admin) | Form with validation; after sending, a popup shows the counts per channel |
| Phone notifications | `NotificationProvider` checks every 20 seconds and shows new push messages with `flutter_local_notifications` (Android, Windows and the browser) |

## 7. How to run and test

```bash
# Database (adds the three new tables and demo preferences)
cd api
mysql -u root -p -e "source database/schema.sql"
mysql -u root -p noor_al_iman -e "source database/seed.sql"

# API tests: 55 tests, including 20 for this component
vendor/bin/phpunit

# App tests: 48 tests, including 12 for this component
cd ../app && flutter test
```

Demo accounts: `admin@nooraliman.jo` / `admin123` (prefers Email), `teacher1@nooraliman.jo` / `teacher123` (Push), `teacher2@nooraliman.jo` / `teacher123` (SMS), `supervisor1@nooraliman.jo` / `super123` (Email).
