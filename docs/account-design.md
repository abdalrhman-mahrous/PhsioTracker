# Accounts, phone numbers and sign-in history

First-release design for [issue #1](https://github.com/abdalrhman-mahrous/PhsioTracker/issues/1). The previous review of [Redesign](https://www.figma.com/design/s8EX2ynoGVyIKDoW4IpCxu/physioTracker?node-id=18-65) screens 01–03B and 09 found no phone field. Add it to patient setup and Edit Profile.

## Approved for the first release

Each Google account can have one role, Patient or Doctor. The role stays empty until the person chooses. Once selected, only the matching profile is allowed.

Patients must enter a phone number alongside their full name and age during profile setup. They can change it later in Edit Profile. Doctors can complete setup without a phone number.

Only the patient and doctors with an active link to that patient can view the phone number. When a link ends, that doctor loses access to the number. Clinic administrator status alone grants no access.

## First-release defaults

Keep the age field shown in the design. Record the age in whole years and the date the patient supplied it. Update that date when they correct their age. The recorded age can become outdated, so show when it was recorded. A photo is optional.

Save the role as soon as it is selected. On every return, check the saved role and required details, even if the person is still signed in. Only the patient can edit their own phone number. The server checks access each time it returns the number.

## What happens when someone signs in?

```text
Google sign-in succeeds
  └─ Find the account by its Google ID, creating it only on the first visit
      ├─ Record one successful sign-in
      └─ Check setup
          ├─ No role chosen → show role selection
          ├─ Patient name, age or phone number missing → resume patient setup
          ├─ Doctor details missing → resume doctor setup
          ├─ Doctor awaiting clinic verification → show verification
          └─ Setup complete → open the appropriate home screen
```

Opening the app while already signed in resumes the same account without adding a sign-in. A failed or canceled attempt adds no successful sign-in. A later successful sign-in after logging out adds another entry.

## How the tables connect

```text
users — one row per Google account
  ├── role → at most one matching profile
  │     ├── unset   → no profile
  │     ├── Patient → patients.user_id = users.id
  │     └── Doctor  → doctors.user_id = users.id
  └── sign_ins.user_id = users.id → zero or more retained sign-ins
```

For example, Hana signs in, selects Patient and leaves before entering her age. When she signs in again, we find the same account, say number 42. Both sign-in rows point to 42. She resumes setup without creating a second account.

| Table | Proposed fields | Why |
| --- | --- | --- |
| users | id, unique Google ID, creation time, full name, selected role | Both forms ask for a name. Allow missing details during setup. |
| patients | user_id, age in years, date age was recorded, phone_number, optional photo location | Keep patient details separate from doctor verification. Store the number as text to preserve country codes and leading zeros. |
| doctors | user_id, clinic verification reference | Selecting Doctor alone grants no access. Issue #2 covers clinic checks and links to patients. |
| sign_ins | id, user_id, sign-in time | Count visits that actually require signing in. Keep exercise commitment separate. |

## Sign-in history

Count one sign-in when the server accepts a Google sign-in and starts a new app session, even if setup is unfinished. A session is the period the app keeps someone signed in. Resuming or renewing it adds nothing. Count a new sign-in after expiry or sign-out once, even if the same request is retried.

Keep individual sign-in times for a rolling 12 months. This supports monthly counts over the past year without keeping a permanent activity history. Use UTC for timestamps. Reports exclude entries older than 12 calendar months at query time. A daily cleanup deletes those entries. Keep the account creation time and exercise records independent of this cleanup.

## Review examples

| Try this | Expected result |
| --- | --- |
| Hana reopens the app still signed in with her phone field empty. | Resume patient setup. No new sign-in or role selection. |
| Hana finishes setup without a photo, then signs out and back in. | Open patient home. Add one sign-in to the same account. |
| A doctor chooses Doctor and leaves before verification. | Resume verification once the name is saved. No patient access. |
| Two doctors are linked to Hana and one link ends. | Only Hana and the remaining linked doctor can still view the number. |
| Run a report at noon UTC on 1 June 2027. | Keep a sign-in at noon UTC on 1 June 2026. Exclude one a minute earlier and delete it at the next cleanup. |
