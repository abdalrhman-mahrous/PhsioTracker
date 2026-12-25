# Who can see and change a patient's plan?

First-release proposal for [issue #2](https://github.com/abdalrhman-mahrous/PhsioTracker/issues/2). The previous review of [Redesign](https://www.figma.com/design/s8EX2ynoGVyIKDoW4IpCxu/physioTracker?node-id=18-65) covered screens 03B, 06 and 10–11B. The approval and removal controls below are proposed additions.

Salem Center verifies the doctor. The patient decides which verified doctors can see and manage their care. Each doctor needs a separate approval.

## 1. Verify the doctor

1. The doctor signs in, chooses Doctor and saves their name. They can resume verification later.
2. A designated Salem Center administrator checks the doctor's identity and staff membership against the clinic roster. The administrator confirms the name patients will see and issues a single-use clinic QR for that doctor's account, valid for 10 minutes. Changing the profile name cannot override the verified name.
3. The doctor scans it on 03B. The server checks the signed-in account, role, clinic, expiry and unused status. In one operation it consumes the invitation and records the doctor, clinic, approving administrator and verification time.
4. The verified doctor can request a patient link. Their patient list starts empty. Repeating a successful scan on that account shows the existing verification.

An invalid, expired, withdrawn or mismatched invitation leaves access unchanged. Direct the doctor to the administrator for a replacement. Issuing a replacement invalidates the previous invitation. Only authorized clinic staff can issue invitations or withdraw verification. That authority alone gives no access to patient records.

## 2. Connect each doctor to the patient

1. The patient opens screen 06 after setup. Show a temporary QR and a manual code for the same invitation. Both expire together after 10 minutes, replacement or first successful use. Neither contains contact or medical details.
2. A verified doctor scans or types the code on screen 10. The server checks the invitation and creates a pending request in one operation. The doctor sees only the request status.
3. The patient sees the doctor's verified identity, clinic and requested permissions, including phone access and changes to the shared plan. Only that patient can approve or decline. The doctor can withdraw the request. Unanswered requests expire after 24 hours.
4. On approval, check again that the request is pending, unexpired and tied to the doctor's current verification. Record the approval time and show the patient in that doctor's list. A second doctor repeats the process with a fresh invitation.

Each request follows one path. A new request gets its own record so earlier decisions stay visible in the history.

```text
pending ── patient approves ──► active ── access removed ──► ended
    └───── declined, withdrawn or expired ────────────────► closed
```

Allow at most one pending or active request per doctor and patient pair. If the same doctor retries the same request or presents a fresh invitation for an existing link, return their existing status without another alert. Leave the fresh invitation unused. If two doctors submit the same invitation together, only the first can use it. Replaying an old approval cannot reopen an ended link.

For an unknown, expired, used or wrong-purpose code, show “Code unavailable. Ask for a new one.” Reveal no patient details. Limit repeated attempts and keep codes and patient details out of logs. A clinic QR cannot create a patient link, and a patient invitation cannot verify a doctor.

## 3. Share the care plan

| Action | Patient | Verified doctor with active link |
| --- | --- | --- |
| View profile, phone number, plan, progress and assignment history | Own record | Linked patient only |
| Edit patient profile or report completed sets | Own record | No |
| Create, edit or cancel assignments | No | Yes, including another doctor's assignments |
| Approve a new doctor | Yes | No |
| End a link | Any of their own links | Only their own link |

Shared editing lets another treating doctor continue care when the original doctor leaves. Show who originally assigned the exercise and who last changed it. Record each change with its author, time, effective date and previous values. Preserve earlier days and reported sets. If two doctors edit the same version, save the first change and ask the second to review the latest plan before retrying. Personal exercise libraries stay private. Issue #3 covers assignment history in detail.

## 4. End access

Patients can remove a doctor from their linked doctors list. Doctors can leave a patient's care team. A clinic administrator can withdraw a doctor's verification, immediately ending all their active links and closing their pending requests. Record who ended access and when. Reverification requires fresh patient approvals.

For every patient operation, the server checks the signed-in person's identity and permission for that specific record. A doctor needs both current verification and an active link. Check again before saving changes. Deny access by default, including through direct links and open screens. This follows [OWASP authorization guidance](https://cheatsheetseries.owasp.org/cheatsheets/Authorization_Cheat_Sheet.html#validate-the-permissions-on-every-request).

Remove the patient from the former doctor's list and clear displayed patient data when the app learns access ended. Previously seen information cannot be recalled. Keep the patient's assignments, reminders, progress and history intact. Other doctors' links continue independently.

## Walkthrough for review

| Fictional case | Expected result |
| --- | --- |
| Lina chooses Doctor and tries a patient code before verification. | No request is created. The invitation remains usable. |
| Verified Lina requests access twice. Hana declines. | One request, one alert, no access. A later attempt needs a new invitation. |
| Hana approves Lina and Omar separately. Omar edits Lina's assignment. | Both see the updated plan. Lina remains the original author and Omar appears in the change history. |
| Hana removes Lina while Lina has an edit open. | Saving fails. Lina cannot fetch Hana's phone or plan. Omar retains access and Hana's sets remain. |
| Salem Center withdraws Omar's verification and later verifies him again. | His previous links stay ended. Hana must approve a new request. |
