# Work Plan

Who does what in Stages 2 and 3. Each task has a GitHub issue, and the pull request
is added here when it is opened. Status is one of: Todo, In progress, In review, Done.

| Member | GitHub | Main area |
|---|---|---|
| Laith Al Haddad | [@Laith98Dev](https://github.com/Laith98Dev) | API base, students, reports API, deployment |
| Adam Alrefa'e | [@AdamASR-DEV](https://github.com/AdamASR-DEV) | Flutter base, classrooms, attendance, reports screen |
| Yousef Hassan | [@yousef1278](https://github.com/yousef1278) | Login screens, memorization, gifts, documentation |

## Stage 2: Develop (until 25 Dec 2026, feature freeze)

### Foundation

| Task | Issue | Owner | PR | Status |
|---|---|---|---|---|
| T007 Create MySQL database (schema and demo data) | #7 | Laith | #40 | Done |
| T008 PHP API skeleton: routing, database connection, JSON errors | #8 | Laith | #40 | Done |
| T009 Login endpoint with tokens and role checks | #9 | Laith | #40 | Done |
| T010 Flutter project, theme, routes and API client | #10 | Adam | #41 | Done |
| T011 Login screen and role dashboards | #11 | Yousef | #44 | Done |

### Features

| Task | Issue | Owner | PR | Status |
|---|---|---|---|---|
| T012 Students API | #12 | Laith | #40 | Done |
| T013 Student list, form and profile screens | #13 | Laith | #42 | Done |
| T014 Classrooms API with enrollment and capacity check | #14 | Adam | #41 | Done |
| T015 Classroom list, details, form and curricula screens | #15 | Adam | #41 | Done |
| T016 Attendance API | #16 | Adam | #41 | Done |
| T017 Take attendance screen | #17 | Adam | #41 | Done |
| T018 Memorization API and Add Progress screen | #18 | Yousef | #44 | Done |
| T019 Progress and attendance history on the profile | #19 | Yousef | #44 | Done |
| T020 Gifts API | #20 | Yousef | #44 | Done |
| T021 Gift catalog and Give Gift screens | #21 | Yousef | #44 | Done |
| T022 Reports API | #22 | Laith | #40 | Done |
| T023 Reports screen with chart | #23 | Adam | #41 | Done |
| T024 Delete protection and mark inactive | #24 | Laith | #42 | Done |

## Stage 3: Test & Deliver (26 Dec 2026 to 22 Jan 2027)

| Task | Issue | Owner | PR | Status |
|---|---|---|---|---|
| T025 Validation and error states | #25 | Everyone (own features) | | Todo |
| T026 Unit, widget and API tests, test report | #26 | Everyone (own features) | | Todo |
| T027 Deploy on the server and release the APK | #27 | Laith | | Todo |
| T028 README, architecture diagram and user guide | #28 | Yousef | | Todo |
| T029 Arabic translation and right-to-left layout | #31 | Adam | | Todo |
| T030 Performance, accessibility, app icon and splash | #32 | Yousef | | Todo |
| T031 Demo video, final presentation and viva preparation | #34 | Everyone | | Todo |

## How we keep this up to date

- When you open a PR, add its number in the PR column and set the status to In review.
- When the PR is merged into `develop`, set the status to Done.
- These updates go in the same PR as the work, so the table always matches the code.
