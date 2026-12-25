import "dotenv/config";
import { PrismaPg } from "@prisma/adapter-pg";
import { PrismaClient } from "./generated/client.ts";
import { z } from "zod";

const connectionString = z.url({ protocol: /^postgres(ql)?$/ }).parse(process.env.DATABASE_URL);
export const db = new PrismaClient({
  adapter: new PrismaPg({ connectionString, connectionTimeoutMillis: 3000 }),
});

export function requireTestDatabase() {
  const url = new URL(connectionString);
  if (url.hostname !== "127.0.0.1" || url.pathname !== "/physio_test" ||
      url.port !== "55432" || url.search || url.username !== "physio") {
    throw new Error("Use the local physio_test database for tests and fixtures.");
  }
}
