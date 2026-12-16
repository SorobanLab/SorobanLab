# SorobanLab

**Build. Test. Publish. Reproduce Soroban experiments.**

SorobanLab is an open-source experimentation platform for Stellar smart-contract developers. It combines a curated library of reproducible contract experiments, a Rust/Soroban contract registry, a developer CLI, and a web dashboard.

Its purpose is to help developers understand contract behaviour through repeatable experiments—not to replace Stellar's official documentation, `stellar/soroban-examples`, Stellar CLI, or existing security/fuzzing tools.

> **Project status:** Specification and starter documentation. No contract has been implemented or deployed yet. Testnet addresses, transaction hashes, screenshots, and CI badges must only be added after they exist and have been independently verified.

## Why SorobanLab?

Smart-contract behaviour is easier to understand when developers can run a small, isolated experiment, inspect its inputs and outputs, and reproduce the same result.

SorobanLab aims to make those experiments:
- **Reproducible:** each experiment has a versioned manifest and pinned toolchain assumptions.
- **Verifiable:** published experiment manifests and WASM artifacts are identified by SHA-256 hashes.
- **Composable:** contributors can add experiments without changing the platform core.
- **Inspectable:** the dashboard links an experiment to its registry record, source revision, artifact hashes, and test report.
- **Open:** the project is designed around public issues, contribution guides, and automated checks.

## Core components

| Component | Responsibility |
|---|---|
| `scenario-registry` Soroban contract | Records publisher, scenario ID, version, manifest hash, WASM hash, and status on Stellar Testnet |
| Rust contract workspace | Registry plus small contracts used as experiment fixtures |
| `sorobanlab` CLI | Validates manifests, hashes artifacts, checks registry records, and supports reproducible local workflows |
| Next.js dashboard | Browses indexed experiments and displays verification/provenance information |
| Indexer/API | Reads registry events and RPC data; serves a searchable catalogue |
| Experiment packs | Versioned source, manifests, tests, expected outcomes, and run instructions |

## Initial experiment packs

1. **Authorization** — authorized and unauthorized invocations, `require_auth`, and authorization-tree inspection.
2. **Storage and TTL** — instance, persistent, and temporary storage behaviour; explicit TTL refresh and expiry demonstrations.
3. **Cross-contract calls** — contract-to-contract invocation, authorization propagation, and emitted events.
4. **Events and errors** — event topics/data, structured contract errors, and client-side decoding.
5. **WASM upgrade lifecycle** — controlled upgrade demonstration with explicit authorization and rollback/compatibility notes. This pack is educational and must not imply that every contract should be upgradeable.

The first release should prioritize the registry plus the first three experiment packs. The remaining packs can follow after the deployment and reproducibility pipeline is stable.

## Architecture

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

See [Architecture](docs/ARCHITECTURE.md), [Project Specification](docs/PROJECT_SPEC.md), and [Contract Specifications](docs/CONTRACTS.md).

## Technology choices

- **Contracts:** Rust and `soroban-sdk`.
- **Contract build/deploy:** Stellar CLI.
- **WASM target:** `wasm32v1-none` (Rust 1.84+).
- **CLI:** Rust (workspace package) for native developer workflows.
- **Web:** Next.js + TypeScript.
- **API/indexer:** TypeScript service; PostgreSQL for indexed read models.
- **Network:** Stellar Testnet for development and initial public demonstration.
- **License:** Apache-2.0.

Pin exact tool versions in `rust-toolchain.toml`, Cargo lockfiles, and JavaScript lockfiles after the first clean build. The Stellar CLI major version must be compatible with or newer than the `soroban-sdk` major version. Check current official docs before updating the toolchain.

## Quick start (planned commands)

These commands describe the intended workflow. They become authoritative only after the implementation lands and CI verifies them.

```bash
# Prerequisites: Rust 1.84+, Stellar CLI, Node.js LTS, pnpm, PostgreSQL
git clone https://github.com/<OWNER>/sorobanlab.git
cd sorobanlab

# Rust contracts and CLI
cargo test --workspace
stellar contract build

# Web and API
pnpm install
pnpm --filter @sorobanlab/web dev
```

See [Deployment](docs/DEPLOYMENT.md) for the Testnet release sequence. Do not commit secret keys, seed phrases, funded account credentials, or `.env` files.

## Repository status and milestones

- [x] Repository created and public
- [ ] Workspace and CI compile
- [x] Registry contract implemented and unit-tested
- [x] Registry deployed to Stellar Testnet
- [x] Contract ID and deployment transaction independently verified
- [ ] CLI validates manifests and hashes
- [ ] Indexer consumes registry events
- [ ] Dashboard displays verified registry entries
- [ ] First experiment packs pass repeatable tests
- [ ] Contributor issues and documentation published

## Contributing

Contributions are welcome. Start with [CONTRIBUTING.md](CONTRIBUTING.md), review the [roadmap](docs/CONTRIBUTOR_ROADMAP.md), and look for issues labelled `good first issue`.

Every contribution should include:
- A clear problem statement and scope.
- Tests or reproducible validation steps.
- Documentation updates where behaviour changes.
- No unverified claims about deployments or security.

## Security

SorobanLab is an educational and developer-infrastructure project. It is **not audited** and must not be treated as a production security scanner or a guarantee that a contract is safe.

Please do not publish exploitable vulnerability details in public issues. Follow [SECURITY.md](SECURITY.md).

## Useful references

- [Stellar Developer Documentation](https://developers.stellar.org/)
- [Soroban Rust SDK](https://github.com/stellar/rs-soroban-sdk)
- [Official Soroban examples](https://github.com/stellar/soroban-examples)
- [Stellar ecosystem resources](https://github.com/stellar/ecosystem-resources)
- [Stellar CLI](https://developers.stellar.org/docs/tools/stellar-cli)
