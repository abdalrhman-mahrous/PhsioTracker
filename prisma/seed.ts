import { randomBytes } from "node:crypto";
import { db, requireTestDatabase } from "../src/db.ts";

const at = (day: number, time = "00:00") => new Date(`2026-06-0${day}T${time}:00Z`);
const digest = () => randomBytes(32).toString("hex");
const zone = "Africa/Cairo";

requireTestDatabase();
try {
  await db.$transaction(async (tx) => {
    // One atomic fixture. Leave existing test edits intact on subsequent runs.
    if (await tx.users.findUnique({ where: { google_id: "fixture-hana" } })) return;

    const hana = await tx.users.create({ data: {
      google_id: "fixture-hana", role: "PATIENT", full_name: "Hana Example",
      created_at: at(1), patients_rows: { create: {
        age_years: 30, age_recorded_on: at(1), phone_number: "FICTIONAL",
      }},
      sign_ins_rows: { create: { session_start_id: "fixture-session", signed_in_at: at(1) } },
    }});
    const staff = await tx.clinic_staff.create({ data: {
      staff_identity: "fixture-staff", authorized_at: at(1),
      clinic: { create: { name: "Example Clinic", time_zone: zone } },
    }});

    async function doctor(name: string, ended: boolean) {
      const user = await tx.users.create({ data: {
        google_id: "fixture-" + name, full_name: name + " Example", role: "DOCTOR",
        created_at: at(1), doctors_rows: { create: {} },
      }});
      const invite = await tx.clinic_invites.create({ data: {
        staff_id: staff.id, doctor_id: user.id, verified_name: name + " Example",
        code_digest: digest(), issued_at: at(1), expires_at: at(1, "00:10"), consumed_at: at(1, "00:02"),
      }});
      const verification = await tx.verifications.create({ data: {
        doctor_id: user.id, clinic_invite_id: invite.id, verified_at: at(1, "00:02"),
      }});
      const patientInvite = await tx.patient_invites.create({ data: {
        patient_id: hana.id, qr_digest: digest(), manual_code_digest: digest(),
        issued_at: at(1, "00:10"), expires_at: at(1, "00:20"), consumed_at: at(1, "00:12"),
      }});
      await tx.care_links.create({ data: {
        doctor_id: user.id, patient_id: hana.id, verification_id: verification.id,
        patient_invite_id: patientInvite.id, requested_at: at(1, "00:12"),
        expires_at: at(2, "00:12"), decided_at: at(1, "00:13"),
        status: ended ? "ENDED" : "ACTIVE",
        ...(ended && { ended_at: at(3, "08:00"), ended_by_user_id: hana.id, end_reason: "Patient removed link" }),
      }});
      return user.id;
    }

    const lina = await doctor("Lina", true);
    const omar = await doctor("Omar", false);
    const exercise = { name: "Example movement", video_url: "https://example.invalid/exercise" };
    await tx.library_items.create({ data: { owner_doctor_id: lina, ...exercise } });
    const assignment = await tx.assignments.create({ data: {
      patient_id: hana.id, original_doctor_id: lina, created_at: at(1, "06:00"),
      confirmation_id: "fixture-course", time_zone: zone,
    }});
    const plan = {
      ...exercise, assignment_id: assignment.id, start_date: at(1), end_date: new Date("2026-06-12"),
      weekdays: [1, 3, 5], reps_per_set: 8, seconds_per_rep: 0, rest_seconds_between_sets: 30,
    };
    const first = await tx.plan_versions.create({ data: {
      ...plan, version_number: 1, action: "CREATE", acting_doctor_id: lina, sets_per_day: 3,
      saved_at: at(1, "06:00"), effective_at: at(1, "06:00"),
    }});
    const edit = await tx.plan_versions.create({ data: {
      ...plan, version_number: 2, action: "EDIT", acting_doctor_id: omar, sets_per_day: 4,
      saved_at: at(2, "06:00"), effective_at: at(2, "21:00"),
    }});
    await tx.plan_versions.create({ data: {
      ...plan, version_number: 3, action: "CANCEL", acting_doctor_id: omar, sets_per_day: 4,
      saved_at: at(3, "09:00"), effective_at: at(3, "09:00"),
    }});

    for (const [day, version] of [[1, first], [3, edit]] as const) {
      for (let n = 1; n <= version.sets_per_day; n++) {
        const state = n <= 2 ? "CHECKED" : day === 1 ? "UNCHECKED" : "WITHDRAWN";
        const set = await tx.daily_sets.create({ data: {
          assignment_id: assignment.id, plan_version_id: version.id, local_date: at(day),
          set_number: n, state, revision: state === "UNCHECKED" ? 0 : 1,
        }});
        if (state === "CHECKED") await tx.set_changes.create({ data: {
          patient_id: hana.id, daily_set_id: set.id, request_id: `fixture-${day}-${n}`,
          previous_state: "UNCHECKED", new_state: state, changed_at: at(day, "07:0" + n),
        }});
      }
      await tx.reminder_days.create({ data: { patient_id: hana.id, local_date: at(day), status: "SKIPPED" } });
    }
  });
  console.log("Fictional test records ready.");
} finally {
  await db.$disconnect();
}
