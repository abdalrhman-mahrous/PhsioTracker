// Local alternative when Docker Desktop and WSL are unavailable.
import { execFileSync } from "node:child_process";
import { existsSync, readFileSync, writeFileSync, unlinkSync } from "node:fs";
import { resolve } from "node:path";
import { parseEnv } from "node:util";
import pg from "pg";

const bin = resolve(".local/node_modules/@embedded-postgres/windows-x64/native/bin");
const data = resolve(".local/pgdata");
const run = (tool, args) => execFileSync(resolve(bin, tool + ".exe"), args,
  { windowsHide: true, stdio: "inherit" });

if (process.argv[2] === "stop") {
  run("pg_ctl", ["-D", data, "stop", "-m", "fast"]);
} else {
  const { POSTGRES_PASSWORD: password } = parseEnv(readFileSync(".env", "utf8"));
  if (!password) throw new Error("Generate .env first");
  if (!existsSync(resolve(data, "PG_VERSION"))) {
    const pw = resolve(".local/init-password");
    writeFileSync(pw, password, {flag: "wx", mode: 0o600});
    try {
      run("initdb", ["-D", data, "-U", "physio", "-A", "scram-sha-256",
        "--pwfile=" + pw, "--locale=C", "-E", "UTF8"]);
    } finally {
      unlinkSync(pw);
    }
  }
  run("pg_ctl", ["-D", data, "-l", resolve(".local/postgres.log"),
    "-o", "-h 127.0.0.1 -p 55432", "-w", "start"]);
  const admin = new pg.Client({host: "127.0.0.1", port: 55432, user: "physio",
    database: "postgres", password});
  await admin.connect();
  try {
    const result = await admin.query("SELECT 1 FROM pg_database WHERE datname = 'physio_test'");
    if (!result.rowCount) await admin.query("CREATE DATABASE physio_test");
  } finally {
    await admin.end();
  }
}
