import { pool } from "./db/pool";

const POLL_INTERVAL_MS = parseInt(process.env.POLL_INTERVAL_MS ?? "5000");
const RPC_URL = process.env.STELLAR_RPC_URL ?? "https://soroban-testnet.stellar.org";
const CONTRACT_ID = process.env.REGISTRY_CONTRACT_ID ?? "";

// Tracks the last ledger sequence we processed
let lastLedger = 0;

export function startPoller() {
  if (!CONTRACT_ID) {
    console.warn("REGISTRY_CONTRACT_ID not set — poller is disabled");
    return;
  }

  console.log(`Starting event poller for contract ${CONTRACT_ID}`);
  setInterval(poll, POLL_INTERVAL_MS);
}

async function poll() {
  try {
    // TODO: implement real Stellar RPC getEvents call
    // This is a placeholder that will be replaced with:
    //   const sdk = await import("@stellar/stellar-sdk");
    //   const server = new sdk.SorobanRpc.Server(RPC_URL);
    //   const events = await server.getEvents({ ... });
    //   for (const event of events.events) { await upsertScenario(event); }
    console.debug(`[poller] tick — lastLedger=${lastLedger} (not yet implemented)`);
  } catch (err) {
    console.error("[poller] error:", err);
  }
}

async function upsertScenario(event: {
  publisher: string;
  scenario_id: string;
  version: number;
  manifest_hash: string;
  wasm_hash: string;
  registered_at: number;
  ledger_sequence: number;
  tx_hash: string;
}) {
  await pool.query(
    `INSERT INTO scenarios
       (publisher, scenario_id, version, manifest_hash, wasm_hash, status, registered_at, updated_at, ledger_sequence, tx_hash)
     VALUES ($1, $2, $3, $4, $5, 'active', $6, $6, $7, $8)
     ON CONFLICT (publisher, scenario_id)
     DO UPDATE SET
       version        = EXCLUDED.version,
       manifest_hash  = EXCLUDED.manifest_hash,
       wasm_hash      = EXCLUDED.wasm_hash,
       updated_at     = EXCLUDED.updated_at,
       ledger_sequence = EXCLUDED.ledger_sequence,
       tx_hash        = EXCLUDED.tx_hash`,
    [
      event.publisher,
      event.scenario_id,
      event.version,
      event.manifest_hash,
      event.wasm_hash,
      event.registered_at,
      event.ledger_sequence,
      event.tx_hash,
    ]
  );
}
