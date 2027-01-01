# Notification Management System: Use Case Scenarios

These scenarios match the "Use Case Diagram" page in [`Notification System.drawio`](Notification%20System.drawio).

**Actors:** Admin, Teacher, Supervisor. All three are a *Staff User*, so they share UC3, UC4 and UC5.

---

## UC1: Post an announcement

| | |
|---|---|
| **Actor** | Admin |
| **Goal** | Send one message to a group of staff, each by their own preferred method |
| **Precondition** | The admin is signed in |
| **Includes** | Choose audience; Send by each user's preferred channel |

**Main flow**
1. The admin opens Profile, then Announcements, then taps **New announcement**.
2. The admin types a title and a message and chooses the audience: Everyone, Teachers or Supervisors.
3. The admin taps **Send**.
4. The system saves the announcement and raises the `AnnouncementPosted` event.
5. For every person in the audience except the admin, the system creates the right notification object with the factory and sends it (Email, SMS or Push).
6. The app shows a popup: "Announcement sent. Sent to 3 people", with the count for each method.

**Alternative flows**
- **2a. Invalid input:** the title or message is too short or too long. The form shows the error under the field and nothing is sent.
- **5a. Missing contact detail:** a person who chose Email has no email address (or chose SMS with no phone). Their delivery is recorded as failed, everyone else still receives it, and the popup shows "1 could not be sent".

**Postcondition:** one `Announcement` row exists, plus one `NotificationLog` row per recipient.

---

## UC2: View the delivery report

| | |
|---|---|
| **Actor** | Admin |
| **Precondition** | The admin is signed in |

**Main flow**
1. The admin opens Announcements.
2. The system lists every announcement, newest first, with: audience, how many were sent by email, SMS and push, how many failed, and how many have been read.

**Alternative flow**
- **2a. Nothing sent yet:** the screen shows "No announcements sent yet."

---

## UC3: Choose a notification method

| | |
|---|---|
| **Actor** | Any staff user |
| **Precondition** | The user is signed in |

**Main flow**
1. The user opens Profile and taps **Notification method**.
2. The system shows Email, SMS and Push, with a tick on the current one (Push if never chosen).
3. The user taps a method.
4. The system saves it and shows "Notification method saved". All future messages use this method.

**Alternative flow**
- **3a. The user picks Push:** the app asks for permission to show notifications (Android 13 and newer, and the browser).

---

## UC4: View the inbox and read a message

| | |
|---|---|
| **Actor** | Any staff user |
| **Precondition** | The user is signed in |
| **Extended by** | Mark as read |

**Main flow**
1. The user taps the bell on the home screen. The bell shows the number of unread messages.
2. The system lists the user's messages, newest first. Unread ones are bold with a dot.
3. The user taps a message.
4. The system marks it as read and shows the full text and how it was delivered, for example "Sent by SMS to 0791234567 (simulated)".

**Alternative flows**
- **2a. No messages:** the screen shows "No notifications yet."
- **3a. Mark all as read:** the user taps the double tick at the top, and every message becomes read.
- **4a. Someone else's message:** the API returns 404, so a user can never mark another person's message.

---

## UC5: Receive a push notification

| | |
|---|---|
| **Actor** | Any staff user whose method is Push |
| **Precondition** | The user is signed in and the app is running |

**Main flow**
1. Every 20 seconds the app asks the API for queued push messages.
2. The API returns the new messages and marks them delivered, so each one arrives only once.
3. The app shows each message as a system notification, shows a short popup inside the app, and updates the unread badge.

**Alternative flow**
- **1a. No connection:** the check fails quietly and runs again on the next tick.

---

## UC6: Give a gift (notifies the supervisor)

| | |
|---|---|
| **Actor** | Teacher (the Supervisor receives the result) |
| **Precondition** | The teacher is signed in and the student is in their classroom |
| **Includes** | Notify classroom supervisor |

**Main flow**
1. The teacher gives a gift to a student, as in the main Noor Al-Iman app.
2. The system saves the gift and raises the `GiftGiven` event.
3. `GiftGivenListener` finds the supervisor of the student's classroom and sends "Gift given: Yahya Mansour gave a Mushaf to Ahmad Ali." by the supervisor's preferred method.

**Note:** the gift code only raises an event. It does not know about notifications. This is the Observer pattern: a new reaction can be added later by subscribing a new listener.

---

## Example scenario from the assignment

1. Khadija (teacher2) has chosen **SMS**.
2. The admin posts "Center closed on Thursday" to Teachers.
3. `NotificationFactory::create("sms")` returns an `SmsNotification`. Its `send()` records an SMS to Khadija's phone number.
4. Khadija switches to **Email** in her profile.
5. The admin posts another announcement. This time the factory returns an `EmailNotification`, and the message is recorded as an email to her address.
6. Nothing in `NotificationService` changed between steps 3 and 5: only her saved preference.
