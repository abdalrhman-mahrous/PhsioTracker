# Daily sets, commitment and archives

First-release design for [issue #4](https://github.com/abdalrhman-mahrous/PhsioTracker/issues/4). The previous review of [Redesign](https://www.figma.com/design/s8EX2ynoGVyIKDoW4IpCxu/physioTracker?node-id=18-65) covered screens 04, 07–08, 14 and 16. These rules build on the [access](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/10) and [assignment](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/11) proposals.

## One checkbox per set

A checkbox belongs to one **assignment, clinic-local date and set number**. For example, set 2 of Hana's Monday exercise is separate from set 2 on Tuesday or on a second assignment. Use the clinic time zone saved on the assignment, even if the phone changes time zones.

1. Use the assignment version for that date to determine scheduled weekdays and sets per day. Number sets from 1. Keep the version used for that day so later edits cannot rewrite history.
2. Only the patient can report or correct their own sets. The server checks ownership, today's date, schedule, set number and cancellation status on every change. Doctors with an active link and current verification can read progress.
3. Save the requested state (checked or unchecked) under the unique key above. Treat a missing record as unchecked. Record the patient, previous and new state, assignment version and server time in UTC for each actual change. Count only the current checked state.
4. Repeating a request returns its original result without applying it again. Reject a conflicting edit based on an outdated state and refresh the checkbox. This prevents a delayed retry from reversing a correction.

Patients can undo and recheck sets until the clinic day ends or the assignment is canceled, whichever comes first. After that, freeze the day's record. Reject late submissions, including an offline change arriving after the cutoff, and show the patient what was saved. This keeps the first release simple but prevents next-day corrections.

## One calculation for both views

Use the same records for patient totals, doctor reports and archive details. Select the patient's assignments and dates in the requested inclusive range, applying any exercise filter first. Include past assignments even if they are now archived.

| Day or set | Completed | Due |
| --- | --- | --- |
| Scheduled day through today | Checked sets | All scheduled sets, including unchecked sets |
| Earlier day before a later cancellation | Checked sets | Original scheduled sets, including missed sets |
| Day of cancellation | Sets checked when cancellation took effect | Only those same checked sets |
| Future date, unscheduled day or day after cancellation | 0 | 0 |

The server processes a cancellation and a competing check in order. A check saved first counts. If cancellation wins, reject the check. Keep withdrawn sets visible as canceled in history so the patient can see why the total changed.

**Commitment = 100 × total completed ÷ total due.** Sum first, then round once to the nearest whole percent, rounding halves up. Show the fraction alongside it. When nothing is due, show **No sets due** without a percentage. Sign-ins, repetitions and rest time have no effect. For the last recorded date, use the latest day with a checked set in the selection. Show a dash if none remain.

For example, 3 of 6 plus 2 of 6 gives 5 of 12, or **42%**. If a doctor cancels after 1 of 4 today and yesterday was 2 of 3, the combined result is **3 of 4 (75%)**. Today's three withdrawn sets are excluded. Yesterday's missed set still counts.

## Home and archive

Classify each assignment using its entire history before applying report filters. Check these rules in order.

| State | Rule |
| --- | --- |
| Canceled | Cancellation has taken effect, even before the first set or after all of today's work. |
| Upcoming | The start date is still ahead. Show separately from today's exercises. |
| Active | Today is within the inclusive course dates. Finishing today alone leaves the course active. |
| Completed | The end date has passed, at least one set was due and every due set was completed. |
| Expired | The end date has passed with missed sets. |

Require at least one scheduled day when assigning. A canceled course can show 100% commitment and still belongs in Canceled. Keep archive details read-only, grouped by date, with original instructions, checked, missed and withdrawn sets and the cancellation time where applicable.

On the home screen, show today's scheduled work for active courses. Show **Done today** when all of that work is checked. With active courses but none scheduled today, show **Rest day**. With only upcoming courses, show the next start date. With neither active nor upcoming courses, show **No assignments**, even if the archive contains older courses. Today's completed sets from a canceled course remain in totals and archive details.

## Reminders

Send at most one general reminder per patient per clinic day when reminders are enabled and at least one active assignment still has an unchecked set due today. Link to today's exercises. No individual set needs a fixed session time.

Recheck immediately before sending. Drop pending reminders after completion, cancellation of the last outstanding exercise, disabling reminders or day rollover. If another exercise remains due, keep the general reminder. Undoing a check can make the patient eligible again only if no reminder has gone out that day. Recalculate tomorrow from tomorrow's schedule.

## Fictional review cases

| Scenario | Expected result |
| --- | --- |
| Check set 1 twice, undo it and replay the original check on a two-set day. | 0/2 (0%). A fresh check gives 1/2 (50%). |
| Two assignments have 1/1 and 1/3 today. Tomorrow has 6 sets. | 2/4 (50%). Filtering to the second gives 1/3 (33%). |
| Finish 4/4 on the final day. | Active and Done today, then Completed at midnight. No pending reminder. |
| Finish 3/4 on the final day. | Expired at midnight with 3/4 (75%). No further reminders for this course. |
| Cancel before the start date. | Canceled, No sets due, no reminder. |
| Cancel after 1/4 on the only day. | Canceled, 1/1 (100%), three withdrawn sets, no reminder. |
| Cancel one course while another still has 0/2 today. | The second course remains eligible for a reminder. |
| A Monday-only course spans Tuesday. Compare with a patient whose only course ended yesterday. | Tuesday is a rest day for the first patient. The second sees No assignments. Neither receives a reminder. |
