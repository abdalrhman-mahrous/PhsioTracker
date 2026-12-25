# PhysioTracker database review

**Awaiting owner review · [Issue #5](https://github.com/abdalrhman-mahrous/PhsioTracker/issues/5) · No tables created**

Hana has one patient record. Lina and Omar each need permission to see it. They share one exercise plan and read the same completed sets that Hana sees. Removing a doctor's permission leaves the plan and its history intact.

This proposal combines [accounts #9](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/9), [access #10](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/10), [assignments #11](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/11) and [daily tracking #12](https://github.com/abdalrhman-mahrous/PhsioTracker/pull/12). All four are under review. Screen references come from the earlier Redesign review.

## Read the diagram

Each box represents a table. Each row in a table describes one thing, such as one assignment. Look at the symbols next to each box. A fork means **many**, a circle means **optional**, and two bars mean **exactly one**. For example, one assignment has one or more versions. Each version belongs to exactly one assignment.

```mermaid
erDiagram
    users ||--o| patients : "may have"
    users ||--o| doctors : "may have"
    users ||--o{ sign_ins : records
    clinics ||--o{ clinic_staff : authorizes
    clinic_staff ||--o{ clinic_invites : issues
    doctors ||--o{ clinic_invites : receives
    clinic_invites ||--o| verifications : establishes
    patients ||--o{ patient_invites : generates
    patient_invites ||--o| care_links : starts
    verifications ||--o{ care_links : supports
    patients ||--o{ care_links : approves
    doctors ||--o{ care_links : requests
    doctors ||--o{ library_items : owns
    doctors ||--o{ assignments : creates
    patients ||--o{ assignments : receives
    assignments ||--|{ plan_versions : preserves
    doctors ||--o{ plan_versions : authors
    plan_versions ||--o{ daily_sets : defines
    daily_sets ||--o{ set_changes : records
    patients ||--o{ reminder_days : receives
```

The lines show the main relationships. The field guide below includes additional references for recording who performed an action. A library exercise is copied when assigned, so deleting it cannot remove an assignment.

## Field guide

An **ID** is a permanent label for one row. A field such as `patient_id` points to that patient's row. Each table has an `id` unless a different key is listed. Store exact times in UTC and use the assignment's clinic time zone for calendar days.

### Accounts and setup · screens 01–03B and 09

| Table | Fields | What one row means |
| --- | --- | --- |
| users | google_id, created_at, role, full_name | One account per unique Google ID. Role starts empty, then allows only Patient or Doctor. Resume the matching setup if details are missing. |
| patients | user_id (key), age_years, age_recorded_on, phone_number, photo_location, reminders_enabled | One patient profile. Require name, age and phone at setup. Keep phone as text and photo optional. Only the patient edits their profile. |
| doctors | user_id (key) | One doctor profile. The name comes from users. Check current verification separately. |
| sign_ins | user_id, session_start_id, signed_in_at | One successful new session. A unique session start reference prevents duplicates on retry. App opens and renewals add nothing. Delete entries older than 12 calendar months daily. |

**Owner choices already recorded.** Each Google account has one role. Only patients must supply a phone number. They can edit it later. Only the patient and currently verified, actively linked doctors can see it.

### Verification and access · screens 03B, 06 and 10–11B

| Table | Fields | What one row means |
| --- | --- | --- |
| clinics | name, time_zone | Salem Center and its local clock. |
| clinic_staff | clinic_id, staff_identity, authorized_at, withdrawn_at | A staff member authorized to verify doctors. This alone grants no patient access. Staff identity is an open decision below. |
| clinic_invites | staff_id, doctor_id, verified_name, code_digest, issued_at, expires_at, consumed_at, withdrawn_at | One clinic invitation for a specific doctor after a roster check. The staff record identifies the clinic and issuer. |
| verifications | clinic_invite_id, verified_at, revoked_at, revoked_by_staff_id | One successful verification per invitation. Follow the invitation to the doctor and clinic. Keep old verifications after revocation. |
| patient_invites | patient_id, qr_digest, manual_code_digest, issued_at, expires_at, consumed_at, withdrawn_at | One patient invitation. The QR and manual code are two ways to use the same invitation. |
| care_links | patient_invite_id, patient_id, doctor_id, verification_id, requested_at, expires_at, status, decided_at, ended_at, ended_by_user_id, ended_by_staff_id, end_reason | One request and its outcome. The patient and doctor must match the invitation and verification. Keep ended requests for history. |

Both invitation types expire after 10 minutes. Keep only protected comparison values (digests) for the codes. Replace or consume both forms of a patient invitation together. Reject invalid, reused or wrong-purpose invitations without revealing patient details.

Allow one pending or active link per doctor and patient pair. Only the patient approves or declines. The doctor can withdraw a request. Pending requests expire after 24 hours. Either party can end their link. Revoking verification closes all affected requests and links. Reverification requires new patient approvals.

On every read and write, the server checks patient ownership or current verification and an active link for that specific patient. Recheck before saving. Only the patient reports sets. Only authorized doctors manage assignments.

### Shared plan · screens 05, 12–13 and 14D–G

| Table | Fields | What one row means |
| --- | --- | --- |
| library_items | owner_doctor_id, name, video_url | A private reusable exercise. A doctor can also assign an exercise directly. |
| assignments | patient_id, original_doctor_id, created_at, time_zone, confirmation_id | One course for one patient. Repeating the same confirmation by the same doctor returns the same assignment. |
| plan_versions | assignment_id, version_number, action, acting_doctor_id, saved_at, effective_at, plus the instructions below | One complete copy on creation, edit or cancellation. Number versions within the assignment. Keep previous versions unchanged. |

Each version includes `name`, `video_url`, `notes`, `start_date`, `end_date`, `weekdays`, `sets_per_day`, `reps_per_set`, `seconds_per_rep` and `rest_seconds_between_sets`. Use inclusive dates and at least one scheduled day. Copying a URL preserves the link, but the video owner can still remove the video.

Save the first version with the assignment. Any verified, linked doctor can edit or cancel it. Reject changes based on an outdated version. Edits start at the next clinic midnight. Use the highest effective version for the day before checking its weekdays. Cancellation takes effect immediately and overrides even a pending edit. Keep the original doctor and each later author visible.

### Progress and reminders · screens 04, 07–08, 14 and 16

| Table | Fields | What one row means |
| --- | --- | --- |
| daily_sets | assignment_id, local_date, set_number, plan_version_id, state, revision | One scheduled checkbox. The assignment, day and set number together must be unique. The version must belong to that assignment. |
| set_changes | daily_set_id, patient_id, request_id, previous_state, new_state, changed_at | One patient check or undo. A repeated request cannot change the result twice. Reject a stale revision. |
| reminder_days | patient_id, local_date, status, sent_at | One reminder opportunity per patient per clinic day across all assignments. Keep the patient and day combination unique. |

Create unchecked sets for each scheduled day, including days the patient never opens the app. A new assignment starting today adds its sets immediately. If daily processing was missed, rebuild absent rows from the version in effect on that date before reporting. For a cancellation day, use the last plan in force before cancellation and mark missing sets withdrawn. Never generate sets for dates after cancellation.

Patients may correct today's sets until midnight or cancellation, whichever comes first. On cancellation, keep checked sets and mark today's unchecked sets withdrawn. Earlier missed sets stay due. The cancellation version records who withdrew the remaining work and when. A simultaneous check counts only if saved first.

**Calculate both views from these rows.** Filter by patient, assignment and dates through today. Divide checked sets by all checked and unchecked sets in that selection. Exclude withdrawn sets. Round the final percentage once, with halves rounded up. Show **No sets due** when the denominator is zero. The last recorded date is the latest day with a checked set. A separate percentage table would duplicate this calculation.

| Screen | How to decide what appears |
| --- | --- |
| Home | Show upcoming courses separately. Show Rest day if there are active courses but none have work scheduled today. No active or upcoming course means No assignments. Show Done today when all scheduled work on active courses is checked. |
| Archive | Cancellation takes priority. After the inclusive end date, all due sets checked means Completed. Any missed set means Expired. Use the entire course even when the report covers a shorter period. |
| Reminders | Before sending, check that reminders are enabled and an active assignment still has unchecked work today. Send at most once per patient per day, without fixed session times. Discard stale reminders at midnight. |

## Walk through one fictional patient

Follow assignment **A1** down the table. All dates are June 2026 in the clinic's time zone.

| Event | Records and result |
| --- | --- |
| Hana signs in, chooses Patient and returns later to finish setup. | One user and one patient profile. Resuming a live session leaves the sign-in count at one. |
| Salem Center verifies Lina and Omar. Hana approves each separately. | Two verifications and two active care links point to one patient. Both doctors can see the same plan. |
| Mon 1 · Lina assigns A1 from her library for Monday, Wednesday and Friday through 12 June. | Version 1 calls for 3 sets. Hana checks 2. Changing the library video afterward leaves A1 unchanged. |
| Tue 2 · Omar changes A1 to 4 sets per day. | Version 2 records Omar as editor and starts Wed 3. Lina remains the original doctor. Tuesday is a rest day. Monday still shows 2/3. |
| Wed 3 · Hana checks set 1 twice and set 2 once. | Four rows refer to version 2. Two are checked. Both doctors see 4/7 (57%) across Monday and Wednesday. |
| Wed 3 · Hana removes Lina. | Lina's link ends. Her open edit is refused. Omar retains access and all seven set rows remain. |
| Wed 3 · Omar cancels A1. | Version 3 stops the course immediately. Wednesday's two unchecked rows become withdrawn. No Friday sets or further reminders for A1. |

**Check the final result.** Monday contributes 2/3 and Wednesday contributes 2/2. Hana and Omar both see **4/5 (80%)**. The archive says **Canceled**. Monday's missed set still counts. Wednesday's two withdrawn sets do not.

## Owner review before implementation

The following defaults need owner review. They affect stored fields or what users can do.

| Open decision | Recommended first release |
| --- | --- |
| Who authorizes the first clinic administrator? | Have the center owner designate the first staff identity during setup. Keep staff authority separate from mobile roles. Confirm the staff sign-in method before building verification. |
| Which clock defines today? | Confirm Salem Center's time zone. Use it for all patients and copy it into each course. |
| How much history should be kept? | Keep sign-ins for 12 months. Confirm retention for ended links, clinical history and correction records separately before deleting any. |
| Can doctors change each other's work? | Allow currently linked, verified doctors to edit or cancel. Keep author and effective time for every version. |
| How should late corrections and cancellation work? | Freeze at midnight or cancellation, including offline changes arriving later. Keep completed work and exclude only withdrawn sets. Review the 80% example above. |
| How should scheduled work be stored? | Keep one row per due set so unopened days count. Confirm reminder preferences and delivery method before adding device-specific fields. |

Review this design and the four linked proposals before creating tables. Backend tools and installation belong to a separately assigned issue #6.
