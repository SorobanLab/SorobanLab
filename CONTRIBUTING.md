# Contributing to SorobanLab

Thank you for your interest in contributing. SorobanLab is an open-source project and relies on the community to build experiment packs, improve tooling, and strengthen documentation.

## Before you start

- Read the [README](README.md) to understand what SorobanLab is and what it is not.
- Check the [Contributor Roadmap](docs/CONTRIBUTOR_ROADMAP.md) to see where the project is and what needs doing.
- Look through open issues for tasks labelled `good first issue` if you are new to the codebase.
- If you want to work on something that is not covered by an existing issue, open one first and describe what you plan to do. This avoids duplicated effort.

## Picking up an issue

1. Comment on the issue to let maintainers know you are working on it.
2. Wait for a maintainer to acknowledge before investing significant time, especially for larger changes.
3. Issues labelled `blocked` are waiting on a dependency — check the roadmap before picking them up.

## Setting up the development environment

### Prerequisites

| Tool | Version | Notes |
|---|---|---|
| Rust | 1.84+ | `rust-toolchain.toml` pins the exact version |
| `wasm32v1-none` target | — | `rustup target add wasm32v1-none` |
| Stellar CLI | compatible with `soroban-sdk` in use | See [Stellar docs](https://developers.stellar.org/docs/tools/stellar-cli) |
| Node.js | LTS | Required for `web/` and `indexer/` |
| pnpm | latest LTS | `npm install -g pnpm` |
| PostgreSQL | 14+ | Required for the indexer |

### Clone and build

```bash
git clone https://github.com/<OWNER>/sorobanlab.git
cd sorobanlab

# Contracts and CLI
cargo test --workspace
stellar contract build

# Web and API
pnpm install
pnpm build
```

### Environment variables

Copy `.env.example` to `.env` and fill in the required values. Never commit `.env`.

```bash
cp .env.example .env
```

---

## Making changes

### Branches

Create a branch from `main`:

```bash
git checkout -b <type>/<short-description>
```

Branch name convention:

| Prefix | Use for |
|---|---|
| `feat/` | New features |
| `fix/` | Bug fixes |
| `docs/` | Documentation only |
| `test/` | Tests only |
| `chore/` | Tooling, CI, dependencies |

### Code style

- **Rust:** `cargo fmt` and `cargo clippy --all-targets -- -D warnings` must pass with no errors.
- **TypeScript:** follow the ESLint and Prettier config in the repo; run `pnpm lint` before committing.
- Follow existing conventions in the file you are editing. If you disagree with a convention, open a separate issue rather than changing it in an unrelated PR.

### Tests

- Every new function in a contract must have at least one unit test covering the happy path and one covering the main error case.
- CLI changes require a corresponding integration test.
- Run the full test suite before opening a PR:

  ```bash
  cargo test --workspace
  pnpm test
  ```

### Documentation

- If your change affects behaviour, update the relevant doc in `docs/` or the README.
- If you add a new environment variable, add it to `.env.example` with a descriptive comment.
- Do not add testnet addresses, contract IDs, or transaction hashes to docs unless they have been independently verified on a block explorer.

### No secrets

Never commit:
- Private keys or seed phrases
- Funded account credentials
- `.env` files
- API keys or tokens

If you accidentally commit a secret, treat it as compromised immediately and rotate it.

---

## Opening a pull request

1. Push your branch and open a PR against `main`.
2. Fill in the PR template: describe what changed, why, and how to verify it.
3. Link the PR to the issue it closes using `Closes #<number>`.
4. Ensure all CI checks pass before requesting a review.
5. Address review feedback in new commits rather than force-pushing while a review is in progress.

### PR requirements

- [ ] `cargo test --workspace` passes
- [ ] `cargo clippy` passes with no warnings
- [ ] `cargo fmt --check` passes
- [ ] `pnpm lint` and `pnpm test` pass (if web/indexer changed)
- [ ] New behaviour is tested
- [ ] Documentation is updated where behaviour changed
- [ ] No unverified claims about deployments or security

---

## Reporting bugs

Open a GitHub issue with:
- A clear, specific title (at least five meaningful words).
- Steps to reproduce.
- Expected behaviour.
- Actual behaviour.
- Environment details: OS, Rust version, Stellar CLI version, Node version.

---

## Proposing new features

Open a GitHub issue with:
- A clear problem statement and who it affects.
- A proposed solution or approach.
- Any alternatives you considered.

Wait for feedback before implementing. Large changes are more likely to be accepted when discussed first.

---

## Code of conduct

Be respectful and constructive. Critique ideas, not people. Maintainers reserve the right to close issues and PRs that are abusive or off-topic.

---

## Questions

Open a GitHub Discussion or comment on the relevant issue. Do not open issues solely to ask general questions about Soroban — refer to the [Stellar Developer Documentation](https://developers.stellar.org/) for those.
