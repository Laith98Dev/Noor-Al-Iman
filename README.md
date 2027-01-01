# Noor Al-Iman: Quran Memorization Center App

Noor Al-Iman is a Flutter app for a Quran memorization center. Today the center keeps
attendance on paper sheets and each teacher tracks progress in a personal notebook, so
records get lost and supervisors can't easily see how a classroom is doing. This app puts
the daily work of the center into one shared system that every staff member can reach
from their phone.

This is our project for **Special Topics in Software Engineering (Flutter and Dart Programming)**
at Amman Arab University, supervised by Ala Ali Hamel Abu Thawabeh.

## What the app does

The app has three roles, and each user only sees the functions of their role.

| Role | Main tasks |
|---|---|
| **Admin** | Manage students, classrooms, curricula and the gift catalog, enroll students in classrooms |
| **Teacher** | Take daily attendance, record memorized verses with an evaluation, give gifts |
| **Supervisor** | Follow the classrooms they supervise through reports and student profiles |

The center's rules are applied automatically. A classroom can't take more students than
its capacity, a student with records can't be deleted (only marked inactive), and each
student's full history of progress, attendance and gifts is kept in one place.

## Tech stack

| Part | Technology |
|---|---|
| Mobile app | Flutter, Dart 3 |
| State management | Provider |
| Navigation | go_router |
| HTTP client | dio |
| Backend | PHP 8.2, Slim 4 REST API |
| Database | MySQL 8 |
| Authentication | JWT tokens, bcrypt password hashing |
| CI | GitHub Actions |

## Repository structure

```
app/          Flutter app (Android, Windows for testing)
api/          PHP REST API
  database/   schema.sql and seed.sql (demo data)
docs/         Phase 1 report, UI/UX designs and diagrams
  design/     screen designs and design system
  diagrams/   use case, navigation flow, architecture, Scrum, Gantt (draw.io + PNG)
.github/      CI and release workflows
```

## Project plan

We follow Scrum over 14 weeks in three stages.

| Stage | Sprints | Dates | Status |
|---|---|---|---|
| 1. Plan & Design | Sprint 0 | until 13 Nov 2026 | Done |
| 2. Develop | Sprints 1 to 3 | 14 Nov to 25 Dec 2026 | Done |
| 3. Test & Deliver | Sprints 4 and 5 | 26 Dec 2026 to 22 Jan 2027 | |

The full requirements, screen designs, data model and API design are in the
[Phase 1 report](docs/Noor_Al-Iman_Phase1_Report.pdf). Tasks are tracked as GitHub Issues
on the project board. Who works on each task, and its pull request, is listed in the
[work plan](docs/WORK_PLAN.md).

## How we work

- `main` holds the work of finished sprints, `develop` holds the current sprint.
- Each task gets its own branch and a pull request into `develop`, reviewed by a teammate.
- At the end of each sprint `develop` is merged into `main`.

## Getting started

You need Flutter 3.50 or newer, PHP 8.2 or newer with the `pdo_mysql` extension, Composer
and MySQL 8.

**1. Create the database**

```bash
cd api
mysql -u root -p -e "source database/schema.sql"
mysql -u root -p noor_al_iman -e "source database/seed.sql"
```

**2. Run the API**

Copy `.env.example` to `.env`, then set your MySQL user and password and a random
`JWT_SECRET` of at least 32 characters.

```bash
composer install
php -S 0.0.0.0:8080 -t public
```

Open `http://localhost:8080/api/health` to check that it is running.

**3. Run the app**

In a second terminal, with an Android emulator open:

```bash
cd app
flutter pub get
flutter run
```

To use a real phone or Windows, see the [app README](app/README.md).

### Demo accounts

These accounts come from `seed.sql` and are only for testing.

| Role | Email | Password |
|---|---|---|
| Admin | `admin@nooraliman.jo` | `admin123` |
| Teacher | `teacher1@nooraliman.jo` | `teacher123` |
| Supervisor | `supervisor1@nooraliman.jo` | `super123` |

### Tests

```bash
cd app && flutter analyze && flutter test
cd api && vendor/bin/phpunit
```

The API tests use the demo database. GitHub Actions runs the same checks on every pull request.

## Team

- Adam Alrefa'e
- Laith Al Haddad
- Yousef Hassan
