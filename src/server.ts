import { z } from "zod";
import { app } from "./app.ts";
import { db } from "./db.ts";

const port = z.coerce.number().int().min(1).max(65535).default(3000).parse(process.env.PORT);
const server = app.listen(port, "127.0.0.1", () => {
  console.log(`PhysioTracker listening on http://127.0.0.1:${port}`);
});

for (const signal of ["SIGINT", "SIGTERM"]) {
  process.once(signal, () => server.close(() => void db.$disconnect()));
}
