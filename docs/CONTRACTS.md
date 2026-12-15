# Contract Specifications

## Overview

SorobanLab contains two categories of Soroban contracts:

1. **Scenario Registry** — the core on-chain infrastructure contract
2. **Experiment fixture contracts** — small contracts used as subjects in experiment packs

All contracts are written in Rust using `soroban-sdk` and compiled to `wasm32v1-none` with the toolchain version pinned in `rust-toolchain.toml`.

---

## Scenario Registry contract

**Crate:** `contracts/scenario-registry`  
**Network:** Stellar Testnet  
**Contract ID:** _to be filled after deployment_  
**Deployment transaction:** _to be filled after deployment_

### Storage layout

| Key type | Key | Value type | Description |
|---|---|---|---|
| Persistent | `Record(publisher: Address, scenario_id: Symbol)` | `ScenarioRecord` | Full record for a registered scenario |
| Instance | `Admin` | `Address` | Contract admin (set once at initialization) |

### Data types

```rust
#[contracttype]
pub struct ScenarioRecord {
    pub publisher:     Address,
    pub scenario_id:   Symbol,
    pub version:       u32,
    pub manifest_hash: BytesN<32>,
    pub wasm_hash:     BytesN<32>,
    pub status:        Symbol,   // "active" | "deprecated" | "draft"
    pub registered_at: u64,      // ledger timestamp
    pub updated_at:    u64,      // ledger timestamp
}

#[contracterror]
pub enum ContractError {
    AlreadyRegistered  = 1,
    NotFound           = 2,
    Unauthorized       = 3,
    InvalidStatus      = 4,
    InvalidVersion     = 5,
}
```

### Functions

#### `initialize(env, admin: Address)`

- Sets the contract admin.
- Can only be called once; subsequent calls return `ContractError::AlreadyRegistered`.
- Requires auth from `admin`.

#### `register(env, scenario_id: Symbol, version: u32, manifest_hash: BytesN<32>, wasm_hash: BytesN<32>)`

- Requires auth from the invoker (the publisher).
- Checks that `(invoker, scenario_id)` is not already registered.
- Checks that `version == 1` for new registrations.
- Stores a `ScenarioRecord` with `status = "active"`.
- Emits event: `topics = ["register", scenario_id], data = { publisher, version, manifest_hash, wasm_hash }`.

#### `update(env, scenario_id: Symbol, version: u32, manifest_hash: BytesN<32>, wasm_hash: BytesN<32>)`

- Requires auth from the original publisher.
- Checks that `version > existing.version`.
- Updates the stored record and emits: `topics = ["update", scenario_id], data = { publisher, version, manifest_hash, wasm_hash }`.

#### `update_status(env, scenario_id: Symbol, status: Symbol)`

- Requires auth from the original publisher.
- Validates `status` is one of `"active"`, `"deprecated"`, `"draft"`.
- Updates the stored record and emits: `topics = ["update_status", scenario_id], data = { publisher, status }`.

#### `get(env, publisher: Address, scenario_id: Symbol) -> Result<ScenarioRecord, ContractError>`

- Read-only. Returns the full record or `ContractError::NotFound`.

#### `get_status(env, publisher: Address, scenario_id: Symbol) -> Result<Symbol, ContractError>`

- Convenience read-only function. Returns just the status field.

### Authorization rules

- `register`, `update`, and `update_status` all call `env.require_auth(&publisher)`.
- No function allows one publisher to modify another publisher's record.
- The admin account has no special privileges over individual records; it exists for potential future governance functions.

### TTL and storage

All `ScenarioRecord` entries use persistent storage. The deployer is responsible for extending TTL as needed. The CLI's `sorobanlab verify` command warns when a record's TTL is below a configurable threshold.

---

## Experiment fixture contracts

Each experiment pack includes one or more small fixture contracts that exist solely to be the subject of experiments. They are intentionally simple and are not intended for production use.

### Pack 1 — Authorization fixtures

**Crate:** `contracts/auth-fixtures`

| Contract | Purpose |
|---|---|
| `SimpleAuth` | Single-function contract that calls `require_auth` on the invoker |
| `MultiAuth` | Demonstrates requiring auth from multiple addresses |
| `AuthTree` | Demonstrates authorization propagation across a cross-contract call |

### Pack 2 — Storage and TTL fixtures

**Crate:** `contracts/storage-fixtures`

| Contract | Purpose |
|---|---|
| `InstanceStorage` | Reads and writes instance storage; demonstrates lifecycle |
| `PersistentStorage` | Reads and writes persistent storage; demonstrates TTL extension |
| `TempStorage` | Reads and writes temporary storage; demonstrates expiry behaviour |

### Pack 3 — Cross-contract call fixtures

**Crate:** `contracts/cross-contract-fixtures`

| Contract | Purpose |
|---|---|
| `Caller` | Invokes a function on a target contract by contract ID |
| `Target` | Simple contract intended to be called by `Caller` |
| `AuthPropagation` | Demonstrates that auth context carries through a cross-contract call |

### Pack 4 — Events and errors fixtures

**Crate:** `contracts/events-errors-fixtures`

| Contract | Purpose |
|---|---|
| `EventEmitter` | Emits events with structured topics and data |
| `ErrorContract` | Returns structured `contracterror` values for client-side decoding |

### Pack 5 — WASM upgrade lifecycle fixtures

**Crate:** `contracts/upgrade-fixtures`

| Contract | Purpose |
|---|---|
| `UpgradeableV1` | Initial version; demonstrates a contract that supports upgrading |
| `UpgradeableV2` | Replacement WASM; demonstrates post-upgrade state compatibility |

> **Note:** The upgrade lifecycle pack is educational. It demonstrates the upgrade mechanism under explicit, authorized conditions. It must not imply that every production contract should be upgradeable.

---

## Build instructions

```bash
# Build all contracts
stellar contract build

# Build a single contract
stellar contract build --manifest-path contracts/scenario-registry/Cargo.toml

# Run all contract unit tests
cargo test --workspace
```

WASM artifacts are output to `target/wasm32v1-none/release/`.

After building, record the SHA-256 hash of each artifact:

```bash
sorobanlab hash target/wasm32v1-none/release/scenario_registry.wasm
```

---

## Deployment

See [DEPLOYMENT.md](DEPLOYMENT.md) for the full Testnet release sequence.

Do not commit contract IDs, deployment transaction hashes, or Testnet account addresses until they have been independently verified on a block explorer.
