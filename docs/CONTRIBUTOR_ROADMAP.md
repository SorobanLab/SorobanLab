# Contributor Roadmap

This roadmap describes the planned milestones for SorobanLab and identifies where external contributors can help at each stage.

The roadmap is intentionally organized by dependency order. Work that is blocked on a prior milestone is marked accordingly.

---

## Milestone 0 — Repository and CI foundation

**Goal:** A clean, compilable workspace with continuous integration.

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Create Cargo workspace with `contracts/` and `cli/` | Infrastructure | Beginner | Open |
| Add `rust-toolchain.toml` pinned to Rust 1.84+ | Infrastructure | Beginner | Open |
| Add `wasm32v1-none` as a workspace target | Infrastructure | Beginner | Open |
| Set up GitHub Actions: `cargo test --workspace` | CI | Beginner | Open |
| Set up GitHub Actions: `stellar contract build` | CI | Intermediate | Open |
| Add `.env.example` with all required variables | Infrastructure | Beginner | Open |
| Add `pnpm` workspace with `web/` and `indexer/` packages | Infrastructure | Beginner | Open |
| Set up GitHub Actions: `pnpm install && pnpm build` | CI | Beginner | Open |

---

## Milestone 1 — Registry contract

**Goal:** A working, unit-tested Soroban registry contract.

**Depends on:** Milestone 0

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Implement `ScenarioRecord` storage type | Contracts | Intermediate | Open |
| Implement `ContractError` enum | Contracts | Beginner | Open |
| Implement `initialize` function | Contracts | Intermediate | Open |
| Implement `register` function with auth | Contracts | Intermediate | Open |
| Implement `update` function | Contracts | Intermediate | Open |
| Implement `update_status` function | Contracts | Intermediate | Open |
| Implement `get` and `get_status` read functions | Contracts | Beginner | Open |
| Write unit tests for `register` happy path | Contracts / Testing | Intermediate | Open |
| Write unit tests for unauthorized `register` | Contracts / Testing | Intermediate | Open |
| Write unit tests for `update` version check | Contracts / Testing | Intermediate | Open |
| Write unit tests for `update_status` valid/invalid values | Contracts / Testing | Beginner | Open |
| Write unit tests for `get` not-found case | Contracts / Testing | Beginner | Open |
| Verify emitted events in unit tests | Contracts / Testing | Intermediate | Open |

---

## Milestone 2 — Testnet deployment

**Goal:** Registry contract live on Stellar Testnet with a verifiable contract ID.

**Depends on:** Milestone 1

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Create deployment keypair and fund via Friendbot | DevOps | Beginner | Open |
| Deploy registry to Testnet and record contract ID | DevOps | Intermediate | Open |
| Initialize registry on-chain | DevOps | Intermediate | Open |
| Verify deployment on Stellar Explorer | DevOps | Beginner | Open |
| Create `docs/deployment-record.md` with verified details | Documentation | Beginner | Open |

---

## Milestone 3 — CLI

**Goal:** A working `sorobanlab` CLI that covers the core developer workflow.

**Depends on:** Milestone 1 (for contract interface); Milestone 2 for end-to-end testing

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Scaffold CLI crate with `clap` | CLI | Intermediate | Open |
| Implement `sorobanlab validate <manifest>` | CLI | Intermediate | Open |
| Implement `sorobanlab hash <file>` | CLI | Beginner | Open |
| Implement `sorobanlab register <manifest>` | CLI | Advanced | Open |
| Implement `sorobanlab verify <scenario_id>` | CLI | Advanced | Open |
| Implement `sorobanlab run <manifest>` | CLI | Advanced | Open |
| Write manifest JSON schema | CLI | Intermediate | Open |
| Write CLI integration tests | CLI / Testing | Intermediate | Open |

---

## Milestone 4 — Experiment packs 1–3

**Goal:** Three complete, reproducible experiment packs.

**Depends on:** Milestone 2 (Testnet) and Milestone 3 (CLI)

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Authorization fixture contracts + tests | Contracts | Intermediate | Open |
| Authorization experiment manifests | Experiments | Intermediate | Open |
| Storage and TTL fixture contracts + tests | Contracts | Intermediate | Open |
| Storage and TTL experiment manifests | Experiments | Intermediate | Open |
| Cross-contract call fixture contracts + tests | Contracts | Advanced | Open |
| Cross-contract call experiment manifests | Experiments | Advanced | Open |
| Verify all three packs run end-to-end with the CLI | Experiments | Intermediate | Open |

---

## Milestone 5 — Indexer and API

**Goal:** An indexer that consumes registry events and an API the dashboard can query.

**Depends on:** Milestone 2

| Task | Area | Difficulty | Status |
|---|---|---|---|
| PostgreSQL schema and migrations | Backend | Intermediate | Open |
| Stellar RPC event polling | Backend | Advanced | Open |
| Registry event decoder | Backend | Advanced | Open |
| `GET /api/scenarios` endpoint | Backend | Intermediate | Open |
| `GET /api/scenarios/:publisher/:id` endpoint | Backend | Intermediate | Open |
| `GET /health` endpoint | Backend | Beginner | Open |
| Integration tests with a local registry | Backend / Testing | Advanced | Open |

---

## Milestone 6 — Dashboard

**Goal:** A Next.js dashboard that browses experiments and displays provenance.

**Depends on:** Milestone 5

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Scaffold Next.js app | Frontend | Beginner | Open |
| Scenario catalogue page | Frontend | Intermediate | Open |
| Scenario detail page (provenance, hashes, explorer links) | Frontend | Intermediate | Open |
| Connect to indexer API | Frontend | Intermediate | Open |
| Responsive layout and basic styling | Frontend | Beginner | Open |

---

## Milestone 7 — Experiment packs 4–5

**Goal:** Events/errors and WASM upgrade lifecycle experiment packs.

**Depends on:** Milestone 4 pipeline is stable

| Task | Area | Difficulty | Status |
|---|---|---|---|
| Events and errors fixture contracts + tests | Contracts | Intermediate | Open |
| Events and errors experiment manifests | Experiments | Intermediate | Open |
| WASM upgrade lifecycle fixture contracts (v1 + v2) + tests | Contracts | Advanced | Open |
| WASM upgrade lifecycle experiment manifests | Experiments | Advanced | Open |

---

## Good first issues

If you are new to the project, start with tasks labelled `good first issue`. These are typically:

- Adding a JSON schema field or validation rule
- Writing a unit test for an already-implemented function
- Improving an error message or documentation string
- Adding a missing `.env.example` variable

See [CONTRIBUTING.md](../CONTRIBUTING.md) for how to pick up and submit work.
