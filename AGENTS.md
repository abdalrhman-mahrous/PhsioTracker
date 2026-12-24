# PhysioTracker project guide

## Required for every change

- Before editing any project file, create a fresh side branch from the latest `origin/main`. This includes documentation, configuration, small fixes and changes to this file.
- Every commit gets its own new branch and new pull request. Never reuse a branch or add another commit to an existing pull request, even for a follow-up on the same issue.
- Push only the new side branch to publish the pull request. Share the pull request link with the owner and stop for review.
- Never edit, commit or push directly to `main`. Never merge a pull request or enable auto-merge. Only the owner approves and merges changes into `main`.

PhysioTracker is an Arabic, right-to-left mobile app for Salem Center. Doctors assign home exercises. Patients record completed sets. Both see progress from the same records.

## Working with the owner

- The owner is learning backend development. Explain one step at a time in plain English. Define new terms using an example from the app. Explain the problem, the proposed choice, why it fits and how to verify it.
- Start with a short status and one decision or next step. Keep the backlog in GitHub. Avoid creating batches of new issues without agreeing on the scope first.
- Keep the desktop free. Use connectors, Git or an authorized GitHub CLI in the background. Do not launch or drive Chrome, take desktop screenshots, move the mouse, type into other windows or change focus unless the owner explicitly asks for that interaction. If access fails, explain the exact blocker. Never request passwords or tokens in chat.
- Prefer simple, testable solutions. Ponytail is installed on the owner's machine. Do not assume another session has loaded it or change hook trust without instruction.

## Source of truth

- [Figma Redesign](https://www.figma.com/design/s8EX2ynoGVyIKDoW4IpCxu/physioTracker?node-id=18-65) is the current design. Ignore the older Mobile screens page. Distinguish a live review from notes about a previous review.
- The local planning files `docs/database-design.md` and `docs/issue-backlog.md` cover the screen map, open questions and original acceptance criteria. Keep decisions documented as they are approved.
- [Repository](https://github.com/abdalrhman-mahrous/PhsioTracker) and [private Kanban board](https://github.com/users/abdalrhman-mahrous/projects/1/views/1) hold current issues and status. Preserve the repository spelling. Confirm the local Git root, remote and existing changes before branch work. Preserve local planning files if the workspace is still outside a checkout.

## Development workflow

1. The owner reviews priorities and explicitly assigns work. A question, a proposed idea or a card in Ready alone does not authorize implementation. Planning and explanations can proceed when requested.
2. Check the assigned issue and its acceptance criteria. Keep new issues unassigned in Backlog for review. Use GitHub Projects and Issues. Track Backlog → Ready → In progress → In review → Done.
3. Keep each pull request focused on a single change. Include the issue number when applicable, a concise summary, checks performed and any limitations. Leave unfinished work open.
4. Use fictional test data. Keep credentials, real phone numbers, QR codes and patient information out of logs, examples, GitHub and commits. Check permissions on the server for every patient operation.

## Roadmap

Issues 1–5 are design work. Issue 6 starts implementation after owner review. Issue 7 connects the first feature end to end.

1. **Accounts** — Google sign-in, role selection, unfinished setup, profile fields, phone number policy and sign-in history.
2. **Access** — Clinic verification, doctor–patient links, approval, revocation and shared records.
3. **Assignments** — Personal exercise library, patient schedules and change history.
4. **Commitment** — Daily sets, calculation rules, archives and reminders.
5. **Review** — Combine the first four decisions into a diagram showing tables and relationships. Walk through sample cases with the owner before creating tables.
6. **Foundation** — Agree on the technology first. Set up the server, test database, versioned database changes, fictional sample data, health check and GitHub Actions.
7. **First feature** — Connect Google sign-in, profile setup, editing and sign-out. Document requests and responses in Swagger/OpenAPI. Test the backend and user flow together.

Node.js, TypeScript, Express, PostgreSQL, Prisma, Zod, Vitest, Supertest and Docker were suggestions. Confirm choices before installation. Build feature by feature and introduce folders or dependencies only when needed. Figma screens alone do not establish that frontend code exists.

## Product rules and open decisions

- Patient setup shows full name, age and photo. Doctor setup shows name and clinic QR verification. Choosing Doctor alone grants no access. Phone tracking is requested but absent from setup and profile editing. Agree on collection, visibility, who needs a number, age versus birth date, role overlap and sign-in retention.
- Count successful sign-ins separately from app opens and exercise completion. Keep account creation time distinct from later visits.
- A clinic QR verifies a doctor. A patient QR or manual code links a patient. Multiple doctors may follow one patient. Confirm who approves, revokes and edits shared assignments.
- A doctor can assign a new exercise or reuse a personal library item. Editing or deleting that item leaves existing assignments intact. Preserve name, video link, notes, date range, weekdays, sets per day, repetitions, seconds per repetition and rest between sets.
- Preserve who assigned, edited or canceled an exercise and when. Edits apply to future days. Cancellation stops future scheduling and reminders while keeping past records. Confirm how same-day cancellations and corrections work.
- Track patient-reported sets by assignment, day and set number. Prevent double counting. Commitment is total completed eligible sets divided by total eligible sets due in the period. Exclude future and canceled sets. Example — 3/6 plus 2/6 gives 5/12, rounded to 42%. Show no sets due when the denominator is zero.
- Distinguish rest days from no assignments. Keep active and upcoming exercises separate from completed, expired and canceled archive entries. Reminders refer to today's exercises without fixed session times.
