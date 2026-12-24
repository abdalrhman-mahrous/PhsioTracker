BEGIN;

-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('PATIENT', 'DOCTOR');

-- CreateEnum
CREATE TYPE "LinkStatus" AS ENUM ('PENDING', 'ACTIVE', 'DECLINED', 'WITHDRAWN', 'EXPIRED', 'ENDED');

-- CreateEnum
CREATE TYPE "PlanAction" AS ENUM ('CREATE', 'EDIT', 'CANCEL');

-- CreateEnum
CREATE TYPE "SetState" AS ENUM ('UNCHECKED', 'CHECKED', 'WITHDRAWN');

-- CreateEnum
CREATE TYPE "ReminderStatus" AS ENUM ('PENDING', 'SENT', 'SKIPPED');

-- CreateTable
CREATE TABLE "users" (
    "id" UUID NOT NULL,
    "google_id" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "role" "Role",
    "full_name" TEXT,

    CONSTRAINT "users_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "patients" (
    "user_id" UUID NOT NULL,
    "age_years" INTEGER,
    "age_recorded_on" DATE,
    "phone_number" TEXT,
    "photo_location" TEXT,
    "reminders_enabled" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "patients_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "doctors" (
    "user_id" UUID NOT NULL,

    CONSTRAINT "doctors_pkey" PRIMARY KEY ("user_id")
);

-- CreateTable
CREATE TABLE "sign_ins" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "session_start_id" TEXT NOT NULL,
    "signed_in_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "sign_ins_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "clinics" (
    "id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "time_zone" TEXT NOT NULL,

    CONSTRAINT "clinics_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "clinic_staff" (
    "id" UUID NOT NULL,
    "clinic_id" UUID NOT NULL,
    "staff_identity" TEXT NOT NULL,
    "authorized_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "withdrawn_at" TIMESTAMPTZ(3),

    CONSTRAINT "clinic_staff_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "clinic_invites" (
    "id" UUID NOT NULL,
    "staff_id" UUID NOT NULL,
    "doctor_id" UUID NOT NULL,
    "verified_name" TEXT NOT NULL,
    "code_digest" TEXT NOT NULL,
    "issued_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "consumed_at" TIMESTAMPTZ(3),
    "withdrawn_at" TIMESTAMPTZ(3),

    CONSTRAINT "clinic_invites_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "verifications" (
    "id" UUID NOT NULL,
    "clinic_invite_id" UUID NOT NULL,
    "doctor_id" UUID NOT NULL,
    "revoked_by_staff_id" UUID,
    "verified_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "revoked_at" TIMESTAMPTZ(3),

    CONSTRAINT "verifications_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "patient_invites" (
    "id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "qr_digest" TEXT NOT NULL,
    "manual_code_digest" TEXT NOT NULL,
    "issued_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "consumed_at" TIMESTAMPTZ(3),
    "withdrawn_at" TIMESTAMPTZ(3),

    CONSTRAINT "patient_invites_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "care_links" (
    "id" UUID NOT NULL,
    "patient_invite_id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "verification_id" UUID NOT NULL,
    "doctor_id" UUID NOT NULL,
    "ended_by_user_id" UUID,
    "ended_by_staff_id" UUID,
    "requested_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expires_at" TIMESTAMPTZ(3) NOT NULL,
    "status" "LinkStatus" NOT NULL DEFAULT 'PENDING',
    "decided_at" TIMESTAMPTZ(3),
    "ended_at" TIMESTAMPTZ(3),
    "end_reason" TEXT,

    CONSTRAINT "care_links_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "library_items" (
    "id" UUID NOT NULL,
    "owner_doctor_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "video_url" TEXT NOT NULL,

    CONSTRAINT "library_items_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "assignments" (
    "id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "original_doctor_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "time_zone" TEXT NOT NULL,
    "confirmation_id" TEXT NOT NULL,

    CONSTRAINT "assignments_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "plan_versions" (
    "id" UUID NOT NULL,
    "assignment_id" UUID NOT NULL,
    "acting_doctor_id" UUID NOT NULL,
    "version_number" INTEGER NOT NULL,
    "action" "PlanAction" NOT NULL,
    "saved_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "effective_at" TIMESTAMPTZ(3) NOT NULL,
    "name" TEXT NOT NULL,
    "video_url" TEXT NOT NULL,
    "notes" TEXT,
    "start_date" DATE NOT NULL,
    "end_date" DATE NOT NULL,
    "weekdays" INTEGER[],
    "sets_per_day" INTEGER NOT NULL,
    "reps_per_set" INTEGER NOT NULL,
    "seconds_per_rep" INTEGER NOT NULL,
    "rest_seconds_between_sets" INTEGER NOT NULL,

    CONSTRAINT "plan_versions_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "daily_sets" (
    "id" UUID NOT NULL,
    "plan_version_id" UUID NOT NULL,
    "assignment_id" UUID NOT NULL,
    "local_date" DATE NOT NULL,
    "set_number" INTEGER NOT NULL,
    "state" "SetState" NOT NULL DEFAULT 'UNCHECKED',
    "revision" INTEGER NOT NULL DEFAULT 0,

    CONSTRAINT "daily_sets_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "set_changes" (
    "id" UUID NOT NULL,
    "daily_set_id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "request_id" TEXT NOT NULL,
    "previous_state" "SetState" NOT NULL,
    "new_state" "SetState" NOT NULL,
    "changed_at" TIMESTAMPTZ(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "set_changes_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "reminder_days" (
    "id" UUID NOT NULL,
    "patient_id" UUID NOT NULL,
    "local_date" DATE NOT NULL,
    "status" "ReminderStatus" NOT NULL,
    "sent_at" TIMESTAMPTZ(3),

    CONSTRAINT "reminder_days_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "users_google_id_key" ON "users"("google_id");

-- CreateIndex
CREATE UNIQUE INDEX "sign_ins_session_start_id_key" ON "sign_ins"("session_start_id");

-- CreateIndex
CREATE UNIQUE INDEX "clinic_staff_clinic_id_staff_identity_key" ON "clinic_staff"("clinic_id", "staff_identity");

-- CreateIndex
CREATE UNIQUE INDEX "clinic_invites_code_digest_key" ON "clinic_invites"("code_digest");

-- CreateIndex
CREATE UNIQUE INDEX "clinic_invites_id_doctor_id_key" ON "clinic_invites"("id", "doctor_id");

-- CreateIndex
CREATE UNIQUE INDEX "verifications_clinic_invite_id_key" ON "verifications"("clinic_invite_id");

-- CreateIndex
CREATE UNIQUE INDEX "verifications_id_doctor_id_key" ON "verifications"("id", "doctor_id");

-- CreateIndex
CREATE UNIQUE INDEX "verifications_clinic_invite_id_doctor_id_key" ON "verifications"("clinic_invite_id", "doctor_id");

-- CreateIndex
CREATE UNIQUE INDEX "patient_invites_qr_digest_key" ON "patient_invites"("qr_digest");

-- CreateIndex
CREATE UNIQUE INDEX "patient_invites_manual_code_digest_key" ON "patient_invites"("manual_code_digest");

-- CreateIndex
CREATE UNIQUE INDEX "patient_invites_id_patient_id_key" ON "patient_invites"("id", "patient_id");

-- CreateIndex
CREATE UNIQUE INDEX "care_links_patient_invite_id_key" ON "care_links"("patient_invite_id");

-- CreateIndex
CREATE INDEX "care_links_patient_id_doctor_id_idx" ON "care_links"("patient_id", "doctor_id");

-- CreateIndex
CREATE UNIQUE INDEX "care_links_patient_invite_id_patient_id_key" ON "care_links"("patient_invite_id", "patient_id");

-- CreateIndex
CREATE INDEX "assignments_patient_id_idx" ON "assignments"("patient_id");

-- CreateIndex
CREATE UNIQUE INDEX "assignments_original_doctor_id_confirmation_id_key" ON "assignments"("original_doctor_id", "confirmation_id");

-- CreateIndex
CREATE UNIQUE INDEX "plan_versions_assignment_id_version_number_key" ON "plan_versions"("assignment_id", "version_number");

-- CreateIndex
CREATE UNIQUE INDEX "plan_versions_id_assignment_id_key" ON "plan_versions"("id", "assignment_id");

-- CreateIndex
CREATE UNIQUE INDEX "daily_sets_assignment_id_local_date_set_number_key" ON "daily_sets"("assignment_id", "local_date", "set_number");

-- CreateIndex
CREATE UNIQUE INDEX "set_changes_request_id_key" ON "set_changes"("request_id");

-- CreateIndex
CREATE INDEX "set_changes_daily_set_id_idx" ON "set_changes"("daily_set_id");

-- CreateIndex
CREATE UNIQUE INDEX "reminder_days_patient_id_local_date_key" ON "reminder_days"("patient_id", "local_date");

-- AddForeignKey
ALTER TABLE "patients" ADD CONSTRAINT "patients_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "doctors" ADD CONSTRAINT "doctors_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "sign_ins" ADD CONSTRAINT "sign_ins_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "clinic_staff" ADD CONSTRAINT "clinic_staff_clinic_id_fkey" FOREIGN KEY ("clinic_id") REFERENCES "clinics"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "clinic_invites" ADD CONSTRAINT "clinic_invites_staff_id_fkey" FOREIGN KEY ("staff_id") REFERENCES "clinic_staff"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "clinic_invites" ADD CONSTRAINT "clinic_invites_doctor_id_fkey" FOREIGN KEY ("doctor_id") REFERENCES "doctors"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "verifications" ADD CONSTRAINT "verifications_clinic_invite_id_doctor_id_fkey" FOREIGN KEY ("clinic_invite_id", "doctor_id") REFERENCES "clinic_invites"("id", "doctor_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "verifications" ADD CONSTRAINT "verifications_revoked_by_staff_id_fkey" FOREIGN KEY ("revoked_by_staff_id") REFERENCES "clinic_staff"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "patient_invites" ADD CONSTRAINT "patient_invites_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "care_links" ADD CONSTRAINT "care_links_patient_invite_id_patient_id_fkey" FOREIGN KEY ("patient_invite_id", "patient_id") REFERENCES "patient_invites"("id", "patient_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "care_links" ADD CONSTRAINT "care_links_verification_id_doctor_id_fkey" FOREIGN KEY ("verification_id", "doctor_id") REFERENCES "verifications"("id", "doctor_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "care_links" ADD CONSTRAINT "care_links_ended_by_user_id_fkey" FOREIGN KEY ("ended_by_user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "care_links" ADD CONSTRAINT "care_links_ended_by_staff_id_fkey" FOREIGN KEY ("ended_by_staff_id") REFERENCES "clinic_staff"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "library_items" ADD CONSTRAINT "library_items_owner_doctor_id_fkey" FOREIGN KEY ("owner_doctor_id") REFERENCES "doctors"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "assignments" ADD CONSTRAINT "assignments_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "assignments" ADD CONSTRAINT "assignments_original_doctor_id_fkey" FOREIGN KEY ("original_doctor_id") REFERENCES "doctors"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "plan_versions" ADD CONSTRAINT "plan_versions_assignment_id_fkey" FOREIGN KEY ("assignment_id") REFERENCES "assignments"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "plan_versions" ADD CONSTRAINT "plan_versions_acting_doctor_id_fkey" FOREIGN KEY ("acting_doctor_id") REFERENCES "doctors"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "daily_sets" ADD CONSTRAINT "daily_sets_plan_version_id_assignment_id_fkey" FOREIGN KEY ("plan_version_id", "assignment_id") REFERENCES "plan_versions"("id", "assignment_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "set_changes" ADD CONSTRAINT "set_changes_daily_set_id_fkey" FOREIGN KEY ("daily_set_id") REFERENCES "daily_sets"("id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "set_changes" ADD CONSTRAINT "set_changes_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- AddForeignKey
ALTER TABLE "reminder_days" ADD CONSTRAINT "reminder_days_patient_id_fkey" FOREIGN KEY ("patient_id") REFERENCES "patients"("user_id") ON DELETE RESTRICT ON UPDATE RESTRICT;

-- A new request is allowed after an earlier link has ended.
CREATE UNIQUE INDEX one_open_link ON care_links(patient_id, doctor_id)
    WHERE status IN ('PENDING', 'ACTIVE');
CREATE UNIQUE INDEX one_current_verification ON verifications(doctor_id)
    WHERE revoked_at IS NULL;

ALTER TABLE patients ADD CHECK (age_years >= 0);
ALTER TABLE plan_versions ADD CHECK (
    version_number > 0 AND start_date <= end_date AND
    cardinality(weekdays) > 0 AND weekdays <@ ARRAY[1,2,3,4,5,6,7] AND
    sets_per_day > 0 AND reps_per_set > 0 AND
    seconds_per_rep >= 0 AND rest_seconds_between_sets >= 0
);
ALTER TABLE daily_sets ADD CHECK (set_number > 0 AND revision >= 0);
ALTER TABLE set_changes ADD CHECK (previous_state <> new_state);

COMMIT;
