# Architecture

## Overview

SorobanLab is composed of five layers that work together to let developers publish, discover, and reproduce Soroban contract experiments.

```mermaid
flowchart LR
  Dev[Developer] --> CLI[SorobanLab CLI]
  Dev --> Web[Next.js dashboard]
  CLI --> Manifest[Scenario manifest + local artifacts]
  CLI --> StellarCLI[Stellar CLI]
  StellarCLI --> RPC[Stellar RPC / Testnet]
  Web --> API[Indexer and API]
  API --> RPC
  RPC --> Registry[Scenario Registry contract]
  Registry --> Events[Registry events]
  Events --> Indexer[Event indexer]
  Indexer --> API
  Web --> API
```

## Components

### 1. Scenario Registry contract

**Location:** `contracts/scenario-registry/`  
**Language:** Rust + `soroban-sdk`  
**Network:** Stellar Testnet (development), Stellar Mainnet (future production)

The registry is the authoritative on-chain record of published experiments. It stores:

| Field | Type | Description |
|---|---|---|
| `publisher` | `Address` | Stellar account that registered the scenario |
| `scenario_id` | `Symbol` | Unique identifier for the scenario |
| `version` | `u32` | Monotonically increasing version number |
| `manifest_hash` | `BytesN<32>` | SHA-256 of the scenario manifest JSON |
| `wasm_hash` | `BytesN<32>` | SHA-256 of the compiled WASM artifact |
| `status` | `Symbol` | `active`, `deprecated`, or `draft` |

The contract emits an event on every `register` and `update_status` call. The indexer consumes these events to build a queryable off-chain read model.

### 2. Rust contract workspace

**Location:** `contracts/`

A Cargo workspace containing:
- `scenario-registry` — the registry contract
- Fixture contracts used as experiment subjects (one sub-crate per experiment pack)

All contracts share a single `Cargo.lock` and are built with the same pinned toolchain.

### 3. SorobanLab CLI

**Location:** `cli/`  
**Language:** Rust

The CLI wraps common developer workflows:

| Command | Description |
|---|---|
| `sorobanlab validate` | Validates a scenario manifest against the schema |
| `sorobanlab hash` | Computes SHA-256 of a manifest or WASM artifact |
| `sorobanlab register` | Submits a scenario to the on-chain registry |
| `sorobanlab verify` | Checks that a local manifest/WASM matches the registry record |
| `sorobanlab run` | Executes an experiment locally using Stellar CLI |

The CLI reads network configuration from environment variables and a local `.sorobanlab.toml` config file. It never reads or writes private keys directly — key management is delegated to Stellar CLI.

### 4. Indexer and API

**Location:** `indexer/`  
**Language:** TypeScript  
**Database:** PostgreSQL

The indexer polls Stellar RPC for contract events emitted by the registry. On each event it upserts a row in the `scenarios` table. The API layer exposes a REST endpoint that the dashboard queries.

```
GET /api/scenarios          — paginated list of registered scenarios
GET /api/scenarios/:id      — single scenario with full provenance
GET /api/scenarios/:id/runs — experiment run results linked to a scenario
```

### 5. Next.js dashboard

**Location:** `web/`  
**Language:** TypeScript + React

A read-only browser interface. It fetches data from the indexer API and renders:
- A browsable catalogue of registered experiments
- Per-experiment provenance: registry record, manifest hash, WASM hash, source revision
- Links to Stellar Explorer for on-chain verification

The dashboard does not hold keys and cannot submit transactions.

## Data flow: registering a scenario

```
Developer
  │
  ├─ sorobanlab validate manifest.json      # schema check
  ├─ sorobanlab hash manifest.json          # compute manifest_hash
  ├─ stellar contract build                 # compile WASM
  ├─ sorobanlab hash contract.wasm          # compute wasm_hash
  └─ sorobanlab register                    # invoke registry contract
       │
       └─► Registry contract (on-chain)
              │
              └─► Event emitted
                     │
                     └─► Indexer picks up event
                            │
                            └─► API serves updated catalogue
                                   │
                                   └─► Dashboard displays entry
```

## Data flow: reproducing an experiment

```
Developer
  │
  ├─ sorobanlab verify <scenario_id>        # fetch registry record, compare hashes
  └─ sorobanlab run <scenario_id>           # execute locally with Stellar CLI sandbox
       │
       └─► Expected output compared against manifest's expected_outcomes
```

## Security boundaries

- The registry contract enforces that only the original publisher can update or deprecate their scenario.
- The CLI never stores or transmits private keys; signing is always delegated to Stellar CLI or a hardware wallet.
- The indexer is read-only with respect to the chain; it cannot submit transactions.
- The dashboard is a static read-only frontend; it holds no credentials.

## Dependency versions

Pin exact versions in:
- `rust-toolchain.toml` (Rust toolchain)
- `Cargo.lock` (Rust crates)
- `package.json` + lockfile (Node packages)

The Stellar CLI major version must be compatible with or newer than the `soroban-sdk` major version in use. Check [Stellar developer docs](https://developers.stellar.org/) before updating either.
