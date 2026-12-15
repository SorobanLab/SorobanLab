import dotenv from "dotenv";
dotenv.config();

import { createApp } from "./api/app";
import { startPoller } from "./poller";
import { pool } from "./db/pool";

const PORT = process.env.PORT ? parseInt(process.env.PORT) : 3001;

async function main() {
  // Verify DB connection
  await pool.query("SELECT 1");
  console.log("Database connection OK");

  // Start event poller
  startPoller();

  // Start API server
  const app = createApp();
  app.listen(PORT, () => {
    console.log(`Indexer API listening on http://localhost:${PORT}`);
  });
}

main().catch((err) => {
  console.error("Fatal error:", err);
  process.exit(1);
});
