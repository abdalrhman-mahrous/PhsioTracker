import { randomBytes } from "node:crypto";
import { writeFileSync } from "node:fs";

const password = randomBytes(24).toString("hex");
writeFileSync(".env", [
  "POSTGRES_PASSWORD=" + password,
  "DATABASE_URL=postgresql://physio:" + password + "@127.0.0.1:55432/physio_test",
  "",
].join("\n"), { mode: 0o600, flag: "wx" });
