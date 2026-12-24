import express from "express";
import { db } from "./db.ts";

export const app = express();
app.disable("x-powered-by");

app.get("/health", async (_request, response) => {
  try {
    await db.$queryRaw`SELECT 1 FROM "users" LIMIT 0`;
    response.json({ status: "ok" });
  } catch {
    response.status(503).json({ status: "unavailable" });
  }
});
