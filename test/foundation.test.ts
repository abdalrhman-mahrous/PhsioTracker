import { afterAll, expect, test, vi } from "vitest";
import request from "supertest";
import { app } from "../src/app.ts";
import { db, requireTestDatabase } from "../src/db.ts";

requireTestDatabase();
afterAll(async () => { await db.$disconnect(); });

test("health checks the migrated database", async () => {
  await request(app).get("/health").expect(200, { status: "ok" });
});

test("health hides database errors", async () => {
  const query = vi.spyOn(db, "$queryRaw").mockRejectedValueOnce(new Error("private detail"));
  try {
    await request(app).get("/health").expect(503, { status: "unavailable" });
  } finally {
    query.mockRestore();
  }
});

test("one course keeps its original sets after an edit and cancellation", async () => {
  const course = await db.assignments.findFirstOrThrow({
    where: { confirmation_id: "fixture-course" },
    include: { plan_versions_rows: { orderBy: { version_number: "asc" } } },
  });
  expect(course.plan_versions_rows.map(v => v.action)).toEqual(["CREATE", "EDIT", "CANCEL"]);
  const links = await db.care_links.findMany({ where: { patient_id: course.patient_id } });
  expect(links.map(l => l.status).sort()).toEqual(["ACTIVE", "ENDED"]);
  const sets = await db.daily_sets.findMany({ where: { assignment_id: course.id } });
  expect(sets).toHaveLength(7);
  const due = sets.filter(s => s.state !== "WITHDRAWN");
  expect(due).toHaveLength(5);
  expect(due.filter(s => s.state === "CHECKED")).toHaveLength(4);
});

test("a patient cannot also have a doctor profile", async () => {
  const patient = await db.users.findUniqueOrThrow({ where: { google_id: "fixture-hana" } });
  await expect(db.doctors.create({ data: { user_id: patient.id } }))
    .rejects.toMatchObject({ code: "P2003" });
});

test("PostgreSQL rejects duplicate checkboxes", async () => {
  const { assignment_id, local_date, set_number, plan_version_id } =
    await db.daily_sets.findFirstOrThrow({ where: {
      plan_version: { assignment: { confirmation_id: "fixture-course" } },
    }});
  await expect(db.daily_sets.create({ data: {
    assignment_id, local_date, set_number, plan_version_id,
  }})).rejects.toMatchObject({ code: "P2002" });
});
