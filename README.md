# PhsioTracker
A physiotherapy management platform that connects doctors and patients, enabling personalized exercise plans, rehabilitation progress tracking, and streamlined treatment management.

## Run the test backend

Use Node.js 24 and npm from the repository root. These commands set up a **local test database only**. Use fictional data. The only HTTP route is `GET /health`.

### 1. Install and configure

```sh
npm ci
node scripts/local-env.mjs
```

The second command creates an ignored `.env` with a random password and a matching database URL. Run it once. Keep this file private and reuse it when restarting. The script refuses to overwrite it. Use a fresh shell without existing DATABASE_URL or POSTGRES_PASSWORD overrides.

### 2. Start PostgreSQL 17

Choose one option. Both use 127.0.0.1 port 55432 and the database name `physio_test`. Each option keeps its own data.

**Docker Compose** with a running Docker engine, also used in GitHub Actions

```sh
docker compose up -d --wait db
```

**Windows x64 without Docker** using a portable PostgreSQL package inside the ignored `.local` folder

```powershell
npm.cmd install --prefix .local @embedded-postgres/windows-x64@17.12.0-beta.19 --ignore-scripts
node scripts/windows-db.mjs
```

Install the portable package only once. Start it again with the second command after a shutdown. If PowerShell blocks npm scripts, use `npm.cmd` in place of `npm`.

### 3. Prepare and verify

```sh
npm run generate
npm run migrate
npm run seed
npm run typecheck
npm test
npm start
```

Prisma generates the TypeScript client locally. A migration is a numbered SQL change. The first creates the 16 tables and the second makes the account role match the profile. The migration command applies pending changes only. Keep applied migrations unchanged.

The seed loads a fictional patient, two doctors and a canceled exercise. It skips the fixture when its patient already exists. The example uses Africa/Cairo for the fictional clinic and weekday numbers 1 (Monday) through 7 (Sunday). Four checked sets, one missed set and two withdrawn sets give 4/5 (80%). The tests depend on this fixture.

Open [the health endpoint](http://127.0.0.1:3000/health). Expect HTTP 200 and `{"status":"ok"}` when the server can query the users table. A database error returns HTTP 503 and `{"status":"unavailable"}`. Set PORT to change the API port.

Press Ctrl+C to stop the API. Stop the database with `docker compose stop db` or `node scripts/windows-db.mjs stop`. Both keep the data. On the next run, start the database and run `npm start`.

## Automated checks

GitHub Actions installs locked packages on Linux, generates disposable credentials, starts a fresh Docker database, checks types, applies the migrations, loads the sample twice and runs Vitest and Supertest. The API binds to loopback only. This setup has no production deployment or patient endpoints.
