import { pool } from "./pool";

const MIGRATIONS = [
  `
  CREATE TABLE IF NOT EXISTS scenarios (
    id              SERIAL PRIMARY KEY,
    publisher       TEXT NOT NULL,
    scenario_id     TEXT NOT NULL,
    version         INTEGER NOT NULL,
    manifest_hash   TEXT NOT NULL,
    wasm_hash       TEXT NOT NULL,
    status          TEXT NOT NULL DEFAULT 'active',
    registered_at   BIGINT NOT NULL,
    updated_at      BIGINT NOT NULL,
    ledger_sequence BIGINT,
    tx_hash         TEXT,
    created_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (publisher, scenario_id)
  );
  `,
  `
  CREATE INDEX IF NOT EXISTS idx_scenarios_publisher ON scenarios (publisher);
  CREATE INDEX IF NOT EXISTS idx_scenarios_status ON scenarios (status);
  `,
];

async function migrate() {
  const client = await pool.connect();
  try {
    for (const sql of MIGRATIONS) {
      await client.query(sql);
    }
    console.log("Migrations complete");
  } finally {
    client.release();
    await pool.end();
  }
}

migrate().catch((err) => {
  console.error("Migration failed:", err);
  process.exit(1);
});
