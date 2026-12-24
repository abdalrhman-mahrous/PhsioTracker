# Exercise assignments and change history

Design for [issue #3](https://github.com/abdalrhman-mahrous/PhsioTracker/issues/3), based on the previous review of [Redesign](https://www.figma.com/design/s8EX2ynoGVyIKDoW4IpCxu/physioTracker?node-id=18-65) screens 05, 12–13 and 14D–G. The timing and storage rules below are first-release proposals.

## Assign an exercise

1. A verified doctor opens a linked patient's plan. The server checks the active link again when saving, following the [access proposal](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/10).
2. The doctor enters a new exercise name and video link or chooses an item from their own library. Choosing an item copies its name and link into the form. A new exercise can be assigned without saving it to the library.
3. The doctor sets the schedule and instructions, reviews the patient and first scheduled day, then confirms. Save the assignment and its first version together. A retry of the same confirmation returns the existing assignment.

Each patient gets an independent copy. Changing or deleting a library item leaves all assigned copies intact. Editing an assignment leaves the library and other patients' plans intact. Only the video URL is copied. If the video owner removes the video, the old link may stop working.

## What to store

| Record | Fields | Purpose |
| --- | --- | --- |
| Library item | ID, owner doctor ID, exercise name, video URL | Private shortcut for future assignments. |
| Assignment | ID, patient ID, original doctor ID, creation time, schedule time zone | One identity for the entire course, including its completed sets. |
| Assignment version | Assignment ID, version number, action, acting doctor ID, saved time, effective time, full plan below | One entry for each creation, edit or cancellation. Keep earlier entries unchanged. |

Number versions from 1 within each assignment. The first version records the original doctor. A cancellation copies the last saved plan for reference and marks the assignment canceled. No version depends on a library item to display its instructions.

| Plan fields copied into each version | Rules |
| --- | --- |
| Exercise name, video URL, patient notes | Require a name and video link. Notes are optional instructions visible to the patient. |
| Start date, end date, weekdays | Include both dates. Choose at least one weekday that occurs in the applicable date range. |
| Sets per day, repetitions per set | Positive whole numbers. |
| Seconds per repetition, rest seconds between sets | Whole seconds. Allow zero for an untimed repetition or no rest. |

Use the clinic's time zone saved with the assignment to decide when a day begins. Store exact event times in UTC. This keeps the doctor and patient on the same schedule even if their phones use different time zones.

## Which plan applies?

**Creation.** The first version takes effect when saved. The first scheduled day can be today or later. Reject a start date in the past.

**Edit.** Any currently verified, linked doctor can change the shared plan. Save a complete new version effective at the start of tomorrow in the assignment's time zone. Today's instructions and sets stay unchanged. For an upcoming course the doctor can move the start date to tomorrow or later. Once the course starts, keep its original start date. Require at least one scheduled day from tomorrow onward in the edited plan.

**Multiple edits.** Start the form from the latest saved version, including pending edits. If another doctor saved a change first, ask the second doctor to reload and review it before saving. Two successive edits for tomorrow both remain in history. The higher version number wins.

**Cancellation.** A verified, linked doctor can stop an active or upcoming assignment immediately. Stop remaining sets and reminders, including those scheduled later today. Keep all reported sets and prior daily requirements. A cancellation overrides pending edits permanently. To restart, create a new assignment. [Issue #4](https://github.com/abdalrhman-mahrous/PhsioTracker/issues/4) will define how a partially completed cancellation day counts toward commitment.

For a historical view, first check whether cancellation had taken effect by the requested time. Otherwise choose the highest version number already effective then. Check that version's date range and weekdays **after** selecting it. If an edit removes Wednesday, never fall back to an older version that included Wednesday. Keep each reported set tied to its assignment, local date, set number and the version used that day.

## Walkthrough with fictional records

Lina assigns Hana an exercise for 1–12 June 2026 on Mondays, Wednesdays and Fridays. All times below use the clinic's local clock.

| When | Action | Expected result |
| --- | --- | --- |
| Mon 1 June, 09:00 | Lina assigns 3 sets of 8 repetitions from her library. | Version 1 applies immediately. Hana reports 2 of 3 sets. |
| Tue 2 June | Lina replaces the library video, then deletes the item. | Hana still sees the original link. Monday still shows 2 of 3. |
| Wed 3 June, 14:00 | Omar, another linked doctor, changes the plan to 4 sets and removes Wednesdays. | Version 2 starts Thu 4 June at midnight. Wednesday still calls for 3 sets. Lina remains the original doctor. |
| Fri 5 June | Hana opens the same assignment. | The plan calls for 4 sets. Wed 10 June has no sets due for this exercise. |
| Mon 8 June, 09:00 | Omar saves 5 sets for tomorrow. | Version 3 is pending. Today still calls for 4 sets. |
| Mon 8 June, 11:00 | Lina cancels after Hana reports one set. | Version 4 stops reminders and further sets immediately. The reported set remains. Version 3 never starts. |

To verify the weekday rule independently, repeat the walkthrough without the last two actions. Wednesday 10 June remains unscheduled and Friday 12 June still has 4 sets.
