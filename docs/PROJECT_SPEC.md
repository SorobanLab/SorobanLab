# Project Specification

## Purpose

SorobanLab is an open-source experimentation platform for Stellar smart-contract developers. Its goal is to make Soroban contract behaviour understandable through small, isolated, reproducible experiments — not to replace official documentation, `stellar/soroban-examples`, Stellar CLI, or existing security and fuzzing tools.

## Problem statement

Developers learning Soroban face a gap between reading documentation and understanding how contracts actually behave at runtime. Official examples demonstrate syntax; they do not always make it easy to:

- Run a single isolated behaviour in a reproducible way
- Confirm that the same inputs always produce the same outputs
- Share a verifiable record of what was run and what the result was
- Build incrementally on prior experiments

SorobanLab addresses this by providing a registry, a CLI, and a dashboard that together make experiments discoverable, reproducible, and verifiable.

## Scope

### In scope

- A Soroban contract that records published experiment scenarios on Stellar Testnet
- A CLI that validates, hashes, registers, and runs experiments
- An indexer that reads registry events and builds a queryable catalogue
- A dashboard that browses and displays experiment provenance
- Five initial experiment packs (see below)
- Contribution infrastructure: issues, documentation, CI

### Out of scope

- Production/mainnet deployment (Testnet only for the initial release)
- Security auditing or formal verification of third-party contracts
- A general-purpose Soroban fuzzing or static-analysis tool
- Wallet integration or user authentication in the dashboard
- Paid or gated features

## Experiment packs

Each pack is a versioned collection of: scenario manifest, contract source, test suite, expected outcomes, and run instructions.

| Pack | Focus |
|---|---|
| **1. Authorization** | `require_auth`, authorized vs. unauthorized invocations, authorization-tree inspection |
| **2. Storage and TTL** | Instance, persistent, and temporary storage; explicit TTL refresh and expiry |
| **3. Cross-contract calls** | Contract-to-contract invocation, authorization propagation, emitted events |
| **4. Events and errors** | Event topics/data, structured contract errors, client-side decoding |
| **5. WASM upgrade lifecycle** | Controlled upgrade with explicit authorization; rollback and compatibility notes |

The first release targets the registry plus packs 1–3. Packs 4–5 follow once the deployment and reproducibility pipeline is stable.

## Scenario manifest format

Each scenario is described by a `manifest.json` file. Required fields:

```json
{
  "schema_version": "1",
  "scenario_id": "auth-require-auth-basic",
  "version": 1,
  "title": "Basic require_auth invocation",
  "pack": "authorization",
  "description": "Demonstrates a successful and a rejected invocation of a contract that calls require_auth.",
  "toolchain": {
    "rust": "1.84.0",
    "soroban_sdk": "21.0.0",
    "stellar_cli": "21.0.0"
  },
  "contract": {
    "source": "contracts/auth-fixtures/src/lib.rs",
    "wasm_hash": "<sha256 of compiled WASM — filled after build>"
  },
  "steps": [
    {
      "description": "Deploy the fixture contract",
      "command": "stellar contract deploy ..."
    }
  ],
  "expected_outcomes": [
    {
      "step": 2,
      "description": "Authorized call returns Ok",
      "expected": "Ok(())"
    },
    {
      "step": 3,
      "description": "Unauthorized call returns auth error",
      "expected": "Err(ContractError::Unauthorized)"
    }
  ]
}
```

The CLI validates manifests against a JSON schema before registration. The `wasm_hash` field is left empty until after the contract is compiled; `sorobanlab hash` populates it.

## Registry contract interface

```rust
// Register a new scenario (publisher = invoker)
fn register(
    env: Env,
    scenario_id: Symbol,
    version: u32,
    manifest_hash: BytesN<32>,
    wasm_hash: BytesN<32>,
) -> Result<(), ContractError>;

// Update the status of an existing scenario (publisher only)
fn update_status(
    env: Env,
    scenario_id: Symbol,
    status: Symbol,   // "active" | "deprecated" | "draft"
) -> Result<(), ContractError>;

// Read a registry entry
fn get(
    env: Env,
    publisher: Address,
    scenario_id: Symbol,
) -> Result<ScenarioRecord, ContractError>;
```

Events emitted on `register`:
```
topics: ["register", scenario_id]
data:   { publisher, version, manifest_hash, wasm_hash }
```

Events emitted on `update_status`:
```
topics: ["update_status", scenario_id]
data:   { publisher, status }
```

## CLI specification

The CLI is a Rust binary named `sorobanlab`.

| Command | Flags | Behaviour |
|---|---|---|
| `validate <manifest>` | — | Validates manifest JSON against schema; exits non-zero on error |
| `hash <file>` | `--format hex\|base64` | Prints SHA-256 of a file |
| `register <manifest>` | `--network`, `--source-account` | Validates, hashes, and submits to registry |
| `verify <scenario_id>` | `--publisher`, `--network` | Fetches registry record and compares against local manifest/WASM |
| `run <manifest>` | `--sandbox` | Executes experiment steps locally using Stellar CLI |

Network configuration is read from environment variables (`STELLAR_RPC_URL`, `STELLAR_NETWORK_PASSPHRASE`, `REGISTRY_CONTRACT_ID`) or a `.sorobanlab.toml` config file. The CLI never reads private keys; it passes `--source-account` to Stellar CLI and lets Stellar CLI handle signing.

## API specification

Base URL: `/api/v1`

| Method | Path | Description |
|---|---|---|
| `GET` | `/scenarios` | Paginated list (`?page=`, `?limit=`, `?pack=`, `?publisher=`) |
| `GET` | `/scenarios/:publisher/:id` | Single scenario record with full provenance |
| `GET` | `/scenarios/:publisher/:id/runs` | Run results linked to a scenario |
| `GET` | `/health` | Service health check |

All responses are JSON. Pagination uses `{ data: [], next_cursor: "..." }`.

## Non-functional requirements

- **Reproducibility:** Given the same manifest, toolchain, and inputs, the same WASM hash and test outcomes must be producible by any developer.
- **Verifiability:** Every published scenario has a SHA-256 hash stored on-chain. Local artifacts can be checked against the registry record.
- **No secrets in source:** No private keys, seed phrases, funded account credentials, or `.env` files may be committed. Use `.env.example` to document required variables.
- **Honest documentation:** Testnet addresses, transaction hashes, screenshots, and CI badges are added only after they exist and are independently verified.
- **License:** Apache-2.0. All dependencies must be compatible.

## Success criteria for initial release

- [ ] Registry contract deployed to Stellar Testnet with a verifiable contract ID and deployment transaction
- [ ] CLI validates, hashes, registers, and verifies a scenario end-to-end
- [ ] Experiment packs 1–3 pass repeatable tests
- [ ] Indexer consumes registry events and serves them via the API
- [ ] Dashboard displays registered scenarios with provenance links
- [ ] All milestones in the README are checked off
