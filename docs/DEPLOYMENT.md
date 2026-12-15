# Deployment

This document describes the Testnet release sequence for SorobanLab. No step should be marked done until it has been independently verified.

> **Security reminder:** Never commit private keys, seed phrases, funded account credentials, or `.env` files. Use environment variables or a secrets manager.

---

## Prerequisites

Verify these are installed and at compatible versions before starting:

| Tool | Minimum version | Check |
|---|---|---|
| Rust | 1.84.0 | `rustc --version` |
| `wasm32v1-none` target | — | `rustup target list --installed` |
| Stellar CLI | compatible with `soroban-sdk` in use | `stellar --version` |
| Node.js | LTS | `node --version` |
| pnpm | latest LTS | `pnpm --version` |
| PostgreSQL | 14+ | `psql --version` |

Pin the Rust toolchain by ensuring `rust-toolchain.toml` is present and committed:

```toml
[toolchain]
channel = "1.84.0"
targets = ["wasm32v1-none"]
```

---

## Step 1 — Set up a Testnet account

1. Generate a fresh keypair for deployment. Do **not** reuse a funded account that holds real assets.

   ```bash
   stellar keys generate --global sorobanlab-deployer --network testnet
   stellar keys address sorobanlab-deployer
   ```

2. Fund the account via Friendbot:

   ```bash
   stellar account fund sorobanlab-deployer --network testnet
   ```

3. Record the public key in `.env.example` (never the secret key):

   ```
   DEPLOYER_PUBLIC_KEY=<public key>
   STELLAR_NETWORK=testnet
   STELLAR_RPC_URL=https://soroban-testnet.stellar.org
   STELLAR_NETWORK_PASSPHRASE="Test SDF Network ; September 2015"
   ```

---

## Step 2 — Build the registry contract

```bash
cargo test --workspace                          # all tests must pass
stellar contract build                          # compile to WASM
```

Compute and record the WASM hash:

```bash
sorobanlab hash target/wasm32v1-none/release/scenario_registry.wasm
```

Store this hash in `docs/deployment-record.md` (see Step 6).

---

## Step 3 — Deploy the registry contract

```bash
stellar contract deploy \
  --wasm target/wasm32v1-none/release/scenario_registry.wasm \
  --source sorobanlab-deployer \
  --network testnet
```

This command prints a contract ID. Record it; do not commit it until it is verified on-chain (Step 5).

---

## Step 4 — Initialize the registry

```bash
stellar contract invoke \
  --id <CONTRACT_ID> \
  --source sorobanlab-deployer \
  --network testnet \
  -- initialize \
  --admin <DEPLOYER_PUBLIC_KEY>
```

Record the transaction hash printed by the CLI.

---

## Step 5 — Verify on-chain

1. Open [Stellar Expert Testnet](https://stellar.expert/explorer/testnet) or the [Stellar Laboratory](https://laboratory.stellar.org/).
2. Search for the contract ID returned in Step 3.
3. Confirm:
   - The contract exists and is active.
   - The deployment transaction matches the hash from Step 3.
   - The `initialize` transaction from Step 4 appears in the contract's transaction history.
4. Only after independent verification, commit the contract ID and transaction hashes to `docs/deployment-record.md`.

---

## Step 6 — Record the deployment

Create `docs/deployment-record.md` with the following (fill in after verification):

```markdown
# Deployment Record

| Field                      | Value |
|---|---|
| Network                    | Stellar Testnet |
| Contract ID                | _verified contract ID_ |
| Deployer public key        | _public key only_ |
| Deployment transaction     | _tx hash_ |
| Initialize transaction     | _tx hash_ |
| Registry WASM SHA-256      | _hash_ |
| Deployment date            | _YYYY-MM-DD_ |
| Stellar CLI version        | _version_ |
| soroban-sdk version        | _version_ |
| Rust toolchain             | _version_ |
```

---

## Step 7 — Deploy experiment fixture contracts

For each fixture contract in the initial release (packs 1–3), repeat Steps 2–5 substituting the fixture contract's crate path.

Register each deployed fixture as a scenario in the registry:

```bash
sorobanlab register experiments/authorization/pack.json \
  --network testnet \
  --source-account sorobanlab-deployer
```

---

## Step 8 — Start the indexer

1. Copy `.env.example` to `.env` and fill in real values (do not commit `.env`).
2. Run database migrations:

   ```bash
   pnpm --filter @sorobanlab/indexer migrate
   ```

3. Start the indexer:

   ```bash
   pnpm --filter @sorobanlab/indexer start
   ```

4. Verify the indexer picks up the registry deployment event and the scenario registration events.

---

## Step 9 — Start the dashboard

```bash
pnpm --filter @sorobanlab/web dev
```

Open the dashboard and confirm registered scenarios appear with correct provenance data (registry record, manifest hash, WASM hash, explorer links).

---

## Rollback notes

There is no on-chain rollback for a deployed Soroban contract. If the registry contract has a critical bug:

1. Deploy a new contract and update `REGISTRY_CONTRACT_ID` in the indexer and CLI configuration.
2. Document the deprecated contract ID in `docs/deployment-record.md`.
3. Update the README to reflect the new contract ID after verification.

---

## Checklist

- [ ] Rust toolchain pinned in `rust-toolchain.toml`
- [ ] All contract unit tests pass
- [ ] WASM built and hash recorded
- [ ] Registry deployed to Testnet
- [ ] Registry initialized
- [ ] Deployment verified on Stellar Explorer
- [ ] Contract ID and transaction hashes committed to `docs/deployment-record.md`
- [ ] Fixture contracts deployed and registered
- [ ] Indexer running and consuming events
- [ ] Dashboard displaying verified entries
