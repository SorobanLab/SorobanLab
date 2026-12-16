#!/usr/bin/env pwsh
# create-issues.ps1
# Creates 38 GitHub issues across Backend, Contracts, CLI, Docs, CI, and Testing.
# Skips the 12 Frontend issues already open.
# Run from the repo root: pwsh scripts/create-issues.ps1

$REPO = "SorobanLab/SorobanLab"

$issues = @(

  # ── BATCH 2 : BACKEND (10) ────────────────────────────────────────────────

  @{
    title  = "[Backend] Implement Stellar RPC event polling in the indexer"
    labels = "backend,enhancement,advanced"
    body   = @"
## Summary
The event poller in ``indexer/src/poller.ts`` is stubbed with a ``console.debug`` call.
It needs to call the Stellar RPC ``getEvents`` endpoint, decode registry contract events,
and upsert rows into the ``scenarios`` table.

## File locations
- ``indexer/src/poller.ts``
- ``indexer/src/db/pool.ts``

## Context
The registry contract emits events on ``register``, ``update``, and ``update_status``.
The poller should page through events from the last processed ledger sequence and persist
the cursor so restarts do not reprocess old events.

## Acceptance criteria
- [ ] Poller calls ``getEvents`` on ``STELLAR_RPC_URL`` filtered to ``REGISTRY_CONTRACT_ID``
- [ ] Decoded register events are upserted into the ``scenarios`` table
- [ ] ``update_status`` events update the ``status`` column of existing rows
- [ ] The last processed ledger sequence is persisted across restarts (env var or DB row)
- [ ] Poller logs errors without crashing the process
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Add GET /api/v1/scenarios/:publisher/:id/runs endpoint"
    labels = "backend,enhancement,intermediate"
    body   = @"
## Summary
The API spec in ``docs/PROJECT_SPEC.md`` defines a ``/scenarios/:publisher/:id/runs``
endpoint for returning experiment run results. This endpoint is not yet implemented.

## File locations
- ``indexer/src/api/routes/scenarios.ts``
- ``indexer/src/db/migrate.ts`` (add ``runs`` table)

## Context
Run results will be stored in a ``runs`` table linking back to ``scenarios``.
For now the endpoint can return an empty array; the schema and route should be in place
so the dashboard can call it.

## Acceptance criteria
- [ ] ``GET /api/v1/scenarios/:publisher/:id/runs`` returns ``{ data: [] }`` for valid scenarios
- [ ] Returns 404 JSON when the scenario does not exist
- [ ] Migration adds a ``runs`` table with ``scenario_id``, ``publisher``, ``status``, ``ran_at`` columns
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Add request validation middleware to the Express API"
    labels = "backend,enhancement,intermediate"
    body   = @"
## Summary
The Express API in ``indexer/src/api/app.ts`` has no input validation.
Query params like ``page`` and ``limit`` could receive non-numeric values and cause runtime errors.

## File locations
- ``indexer/src/api/app.ts``
- ``indexer/src/api/routes/scenarios.ts``
- ``indexer/src/api/middleware/validate.ts`` (new file)

## Context
Add a lightweight validation middleware that coerces and clamps pagination params,
rejects clearly invalid publisher addresses, and returns structured 400 JSON errors.

## Acceptance criteria
- [ ] ``page`` and ``limit`` params are coerced to integers; non-numeric values default to 1 and 20 respectively
- [ ] ``limit`` is clamped to a maximum of 100
- [ ] Invalid requests return ``{ error: "...", field: "..." }`` with HTTP 400
- [ ] Existing happy-path behaviour is unchanged
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Add database connection retry logic on startup"
    labels = "backend,enhancement,intermediate"
    body   = @"
## Summary
``indexer/src/index.ts`` calls ``pool.query('SELECT 1')`` once and exits if it fails.
In containerised environments the database may not be ready immediately on startup.

## File locations
- ``indexer/src/index.ts``
- ``indexer/src/db/pool.ts``

## Context
Add an exponential-backoff retry loop (max 5 attempts, starting at 1s) so the indexer
waits for the database instead of crashing immediately.

## Acceptance criteria
- [ ] Startup retries the DB connection up to 5 times with exponential backoff
- [ ] Each retry attempt logs a warning with the attempt number
- [ ] After 5 failed attempts the process exits with code 1 and a clear error message
- [ ] Successful connection logs a single info message
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Implement GET /health endpoint with DB liveness check"
    labels = "backend,enhancement,good first issue"
    body   = @"
## Summary
The ``/health`` endpoint in ``indexer/src/api/app.ts`` returns ``{ status: 'ok' }`` unconditionally.
It should check the database connection before responding so load balancers and monitoring tools
can detect unhealthy instances.

## File locations
- ``indexer/src/api/app.ts``

## Context
The health check should run a lightweight ``SELECT 1`` query. If it succeeds return
``{ status: 'ok', db: 'ok' }`` with HTTP 200. If it fails return
``{ status: 'error', db: 'unreachable' }`` with HTTP 503.

## Acceptance criteria
- [ ] ``GET /health`` returns HTTP 200 and ``{ status: 'ok', db: 'ok' }`` when DB is reachable
- [ ] Returns HTTP 503 and ``{ status: 'error', db: 'unreachable' }`` when DB is not reachable
- [ ] Check completes within 2 seconds
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Add structured JSON logging to the indexer"
    labels = "backend,enhancement,intermediate"
    body   = @"
## Summary
The indexer uses plain ``console.log`` throughout. Replace this with structured JSON logging
so log lines are machine-parseable in production environments.

## File locations
- ``indexer/src/index.ts``
- ``indexer/src/poller.ts``
- ``indexer/src/api/app.ts``
- ``indexer/src/logger.ts`` (new file)

## Context
Create a minimal logger module that wraps a logging library (e.g. ``pino``) and exports
``logger.info``, ``logger.warn``, ``logger.error``. Replace all ``console.*`` calls with
the structured logger.

## Acceptance criteria
- [ ] All log output is valid JSON with at minimum ``level``, ``msg``, and ``time`` fields
- [ ] Log level is controlled by a ``LOG_LEVEL`` environment variable (default: ``info``)
- [ ] All existing ``console.*`` calls replaced with the structured logger
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Add rate limiting to the indexer API"
    labels = "backend,enhancement,intermediate"
    body   = @"
## Summary
The API has no rate limiting. Add per-IP rate limiting to prevent abuse and protect
the PostgreSQL connection pool.

## File locations
- ``indexer/src/api/app.ts``
- ``indexer/package.json``

## Context
Use ``express-rate-limit`` to apply a limit of 100 requests per minute per IP address.
Return HTTP 429 with a JSON body when the limit is exceeded.

## Acceptance criteria
- [ ] Requests exceeding 100/min from the same IP receive HTTP 429
- [ ] Response body is ``{ error: 'Too many requests, please try again later.' }``
- [ ] The ``/health`` endpoint is excluded from rate limiting
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Write integration tests for the scenarios API routes"
    labels = "backend,testing,advanced"
    body   = @"
## Summary
``indexer/src/api/routes/scenarios.ts`` has no tests. Add integration tests that spin up
the Express app against a real (test) PostgreSQL database and verify the route behaviour.

## File locations
- ``indexer/src/api/routes/scenarios.ts``
- ``indexer/src/__tests__/scenarios.test.ts`` (new file)

## Context
Tests should seed the ``scenarios`` table, call the API routes, and assert on the response
shape and status codes. Use ``supertest`` for HTTP assertions.

## Acceptance criteria
- [ ] ``GET /api/v1/scenarios`` returns paginated results from the seeded table
- [ ] ``GET /api/v1/scenarios/:publisher/:id`` returns a single row or 404
- [ ] Invalid ``page`` and ``limit`` values are handled gracefully (400)
- [ ] Tests run with ``pnpm test`` and pass
"@
  }

  @{
    title  = "[Backend] Add CORS configuration to the indexer API"
    labels = "backend,enhancement,good first issue"
    body   = @"
## Summary
The indexer API does not set CORS headers, which prevents the Next.js dashboard from
calling it from a different origin in production.

## File locations
- ``indexer/src/api/app.ts``
- ``indexer/package.json``

## Context
Add the ``cors`` npm package and configure it to allow requests from the domain set in
a ``CORS_ORIGIN`` environment variable (defaulting to ``http://localhost:3000`` for development).

## Acceptance criteria
- [ ] Requests from ``CORS_ORIGIN`` receive the correct ``Access-Control-Allow-Origin`` header
- [ ] Preflight ``OPTIONS`` requests return HTTP 204 with correct headers
- [ ] Default origin is ``http://localhost:3000`` when ``CORS_ORIGIN`` is not set
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  @{
    title  = "[Backend] Persist indexer cursor to database between restarts"
    labels = "backend,enhancement,intermediate"
    body   = @"
## Summary
The poller in ``indexer/src/poller.ts`` tracks ``lastLedger`` only in memory.
On restart it reprocesses all events from ledger 0, which wastes RPC calls and
may cause duplicate rows.

## File locations
- ``indexer/src/poller.ts``
- ``indexer/src/db/migrate.ts``

## Context
Add a ``indexer_state`` table with a single row storing the last processed ledger sequence.
The poller should read this on startup and write it after each successful poll cycle.

## Acceptance criteria
- [ ] Migration adds ``indexer_state (key TEXT PRIMARY KEY, value TEXT)``
- [ ] Poller reads ``last_ledger`` from ``indexer_state`` on startup
- [ ] Poller writes the latest processed ledger after each successful cycle
- [ ] On first run (no row exists) polling starts from ledger 0
- [ ] ``pnpm build`` passes with no TypeScript errors
"@
  }

  # ── BATCH 3 : CONTRACTS (10) ──────────────────────────────────────────────

  @{
    title  = "[Contracts] Add TTL extension to registry persistent storage entries"
    labels = "contracts,enhancement,intermediate"
    body   = @"
## Summary
Registry records use persistent storage but the contract never extends their TTL.
Records will expire after the default ledger TTL window, making them unreadable.

## File locations
- ``contracts/scenario-registry/src/lib.rs``

## Context
After writing a record with ``env.storage().persistent().set()``, call
``env.storage().persistent().extend_ttl()`` with a sensible threshold and
extend-to value. Expose a public ``extend_ttl`` function so publishers can bump
the TTL without modifying their record.

## Acceptance criteria
- [ ] ``register`` and ``update`` automatically extend TTL to at least 1,000,000 ledgers
- [ ] A public ``extend_ttl(publisher, scenario_id)`` function is added
- [ ] Unit test verifies TTL is extended after registration
- [ ] ``cargo test -p scenario-registry`` passes
"@
  }

  @{
    title  = "[Contracts] Implement MultiAuth fixture for pack 1 authorization experiments"
    labels = "contracts,enhancement,intermediate"
    body   = @"
## Summary
The auth-fixtures crate only contains ``SimpleAuth``. Add a ``MultiAuth`` contract
that demonstrates requiring auth from two distinct addresses on a single invocation.

## File locations
- ``contracts/auth-fixtures/src/lib.rs``

## Context
``MultiAuth`` should expose a function ``dual_action(env, signer_a: Address, signer_b: Address)``
that calls ``require_auth`` on both. This demonstrates that Soroban auth checks are
per-address and both must sign the transaction.

## Acceptance criteria
- [ ] ``MultiAuth`` contract is implemented in ``contracts/auth-fixtures/src/lib.rs``
- [ ] ``dual_action`` calls ``require_auth`` on both ``signer_a`` and ``signer_b``
- [ ] Unit test verifies success when both auths are mocked
- [ ] Unit test verifies failure when only one auth is provided
- [ ] ``cargo test -p auth-fixtures`` passes
"@
  }

  @{
    title  = "[Contracts] Write unit tests for TTL extension in storage fixtures"
    labels = "contracts,testing,intermediate"
    body   = @"
## Summary
``contracts/storage-fixtures/src/lib.rs`` has basic round-trip tests but does not
test the ``extend_ttl`` function on ``PersistentStorage``.

## File locations
- ``contracts/storage-fixtures/src/lib.rs``

## Context
Add tests that call ``extend_ttl`` and verify the function executes without panicking.
The soroban test environment provides ledger manipulation utilities that can be used
to simulate TTL expiry.

## Acceptance criteria
- [ ] Test calls ``extend_ttl`` after storing a value and asserts no panic
- [ ] Test simulates advancing the ledger past the original TTL and verifies the value
  is still readable after the extension
- [ ] ``cargo test -p storage-fixtures`` passes
"@
  }

  @{
    title  = "[Contracts] Implement AuthTree cross-contract authorization fixture"
    labels = "contracts,enhancement,advanced"
    body   = @"
## Summary
Add an ``AuthTree`` contract to the auth-fixtures crate that demonstrates how authorization
context propagates through a cross-contract call chain.

## File locations
- ``contracts/auth-fixtures/src/lib.rs``

## Context
Contract A calls Contract B, which calls ``require_auth`` on the original invoker.
The test should demonstrate that the invoker's auth context is visible to Contract B
when Contract A sets it up correctly, and is absent when it does not.

## Acceptance criteria
- [ ] ``AuthTree`` contract is implemented
- [ ] Unit test demonstrates successful auth propagation across the call chain
- [ ] Unit test demonstrates failure when auth is not propagated
- [ ] ``cargo test -p auth-fixtures`` passes
"@
  }

  @{
    title  = "[Contracts] Add events and errors fixture contract for pack 4"
    labels = "contracts,enhancement,intermediate"
    body   = @"
## Summary
Create the ``EventEmitter`` and ``ErrorContract`` fixture contracts for experiment pack 4
(Events and errors) in a new crate ``contracts/events-errors-fixtures``.

## File locations
- ``contracts/events-errors-fixtures/Cargo.toml`` (new file)
- ``contracts/events-errors-fixtures/src/lib.rs`` (new file)
- ``Cargo.toml`` (add to workspace members)

## Context
``EventEmitter`` should emit a typed event using ``#[contractevent]`` with structured topics
and data. ``ErrorContract`` should return a ``contracterror`` enum value for client-side decoding.

## Acceptance criteria
- [ ] Crate compiles with ``cargo check -p events-errors-fixtures``
- [ ] ``EventEmitter`` emits at least one typed event
- [ ] ``ErrorContract`` returns at least two distinct error variants
- [ ] Unit tests verify event emission and error return values
- [ ] ``cargo test -p events-errors-fixtures`` passes
"@
  }

  @{
    title  = "[Contracts] Add WASM upgrade lifecycle fixture contracts for pack 5"
    labels = "contracts,enhancement,advanced"
    body   = @"
## Summary
Create ``UpgradeableV1`` and ``UpgradeableV2`` fixture contracts for experiment pack 5
(WASM upgrade lifecycle) in a new crate ``contracts/upgrade-fixtures``.

## File locations
- ``contracts/upgrade-fixtures/Cargo.toml`` (new file)
- ``contracts/upgrade-fixtures/src/lib.rs`` (new file)
- ``Cargo.toml`` (add to workspace members)

## Context
``UpgradeableV1`` should store a value and expose an ``upgrade(new_wasm_hash)`` function
protected by admin auth. ``UpgradeableV2`` should include the same storage key plus an
additional field, demonstrating post-upgrade state compatibility.

## Acceptance criteria
- [ ] Both contracts compile with ``cargo check -p upgrade-fixtures``
- [ ] Unit test deploys V1, writes state, upgrades to V2, and reads state confirming compatibility
- [ ] Upgrade function requires admin auth; test verifies unauthorized call fails
- [ ] ``cargo test -p upgrade-fixtures`` passes
"@
  }

  @{
    title  = "[Contracts] Add Caller contract integration test for cross-contract fixtures"
    labels = "contracts,testing,advanced"
    body   = @"
## Summary
``contracts/cross-contract-fixtures/src/lib.rs`` only tests ``Target::add`` directly.
Add an integration test that deploys both ``Target`` and ``Caller``, then calls
``Caller::call_target`` and asserts the result is forwarded correctly.

## File locations
- ``contracts/cross-contract-fixtures/src/lib.rs``

## Context
In the Soroban test environment, register both contracts, pass the Target contract
address to ``call_target``, and assert the returned value equals the expected sum.

## Acceptance criteria
- [ ] Test registers both ``Target`` and ``Caller`` contracts
- [ ] Calls ``Caller::call_target`` with the Target address and two u64 values
- [ ] Asserts the returned value equals their sum
- [ ] ``cargo test -p cross-contract-fixtures`` passes
"@
  }

  @{
    title  = "[Contracts] Implement get_all view function on the registry contract"
    labels = "contracts,enhancement,intermediate"
    body   = @"
## Summary
The registry contract has no way to list all scenarios from a publisher without knowing
each scenario ID. Add a ``get_by_publisher(publisher)`` view that returns all scenario IDs
registered by that address.

## File locations
- ``contracts/scenario-registry/src/lib.rs``

## Context
Maintain a secondary index: a ``Vec<Symbol>`` stored under ``DataKey::PublisherIndex(Address)``
that is updated on each ``register`` call. The ``get_by_publisher`` function reads this vec.

## Acceptance criteria
- [ ] ``register`` appends ``scenario_id`` to the publisher's index vec
- [ ] ``get_by_publisher(publisher)`` returns all scenario IDs for that publisher
- [ ] Returns an empty vec (not an error) for a publisher with no scenarios
- [ ] Unit test verifies index is populated after two registrations
- [ ] ``cargo test -p scenario-registry`` passes
"@
  }

  @{
    title  = "[Contracts] Add contract version constant and get_version function"
    labels = "contracts,enhancement,good first issue"
    body   = @"
## Summary
Add a ``VERSION`` constant and a ``get_version() -> u32`` read function to the registry contract
so callers can check the contract version on-chain without reading the WASM.

## File locations
- ``contracts/scenario-registry/src/lib.rs``

## Context
Define ``const VERSION: u32 = 1;`` and expose it via a ``get_version`` function. This follows
the convention used in many Soroban contracts and makes forward compatibility checks easy.

## Acceptance criteria
- [ ] ``const VERSION: u32 = 1`` is defined
- [ ] ``get_version(env) -> u32`` is implemented and returns ``VERSION``
- [ ] Unit test calls ``get_version`` and asserts the result is 1
- [ ] ``cargo test -p scenario-registry`` passes
"@
  }

  @{
    title  = "[Contracts] Add admin transfer function to the registry contract"
    labels = "contracts,enhancement,intermediate"
    body   = @"
## Summary
The registry contract sets an admin at initialization but provides no way to transfer
admin rights to a new address. Add a ``transfer_admin(new_admin)`` function.

## File locations
- ``contracts/scenario-registry/src/lib.rs``

## Context
``transfer_admin`` should require auth from the current admin, then overwrite the
``DataKey::Admin`` storage entry with the new address. This prevents the contract from
becoming permanently locked to the original deployer.

## Acceptance criteria
- [ ] ``transfer_admin(env, new_admin: Address)`` is implemented
- [ ] Requires auth from the current admin
- [ ] Updates ``DataKey::Admin`` to ``new_admin``
- [ ] Unauthorized call returns ``ContractError::Unauthorized``
- [ ] Unit tests cover both authorized and unauthorized cases
- [ ] ``cargo test -p scenario-registry`` passes
"@
  }

  # ── BATCH 4 : CLI (8) ─────────────────────────────────────────────────────

  @{
    title  = "[CLI] Implement sorobanlab validate command fully"
    labels = "cli,enhancement,intermediate"
    body   = @"
## Summary
``cli/src/commands/validate.rs`` parses the manifest but does not check toolchain version
format, verify that the ``contract.source`` path exists, or validate the ``steps`` array
entries have required fields.

## File locations
- ``cli/src/commands/validate.rs``

## Context
Extend the validation logic to:
1. Check ``toolchain.rust`` parses as a valid semver string
2. Check ``contract.source`` exists on the filesystem relative to the manifest directory
3. Check each step object has ``step`` (number) and ``command`` (non-empty string)

## Acceptance criteria
- [ ] Invalid semver in ``toolchain.rust`` returns a clear error message
- [ ] Non-existent ``contract.source`` path returns an error naming the missing file
- [ ] Steps missing ``step`` or ``command`` fields return a descriptive error
- [ ] Valid manifests still print the success message
- [ ] ``cargo test -p sorobanlab`` passes (add at least two unit tests)
"@
  }

  @{
    title  = "[CLI] Implement sorobanlab register command"
    labels = "cli,enhancement,advanced"
    body   = @"
## Summary
``cli/src/commands/register.rs`` is a stub that prints 'not yet implemented'.
Implement the full registration flow: validate manifest, hash files, invoke the registry contract.

## File locations
- ``cli/src/commands/register.rs``
- ``cli/src/commands/validate.rs``
- ``cli/src/commands/hash.rs``

## Context
The command should:
1. Run ``validate`` on the manifest
2. Hash the manifest JSON file
3. Hash the WASM artifact at ``contract.wasm_hash`` path (error if empty)
4. Invoke ``stellar contract invoke`` as a subprocess passing the computed hashes

## Acceptance criteria
- [ ] Validation failure exits non-zero with a clear message
- [ ] Missing WASM path in manifest exits with an error before attempting the RPC call
- [ ] On success, prints the scenario ID and transaction hash
- [ ] ``--dry-run`` flag prints what would be submitted without sending the transaction
- [ ] ``cargo build -p sorobanlab`` passes
"@
  }

  @{
    title  = "[CLI] Implement sorobanlab verify command"
    labels = "cli,enhancement,advanced"
    body   = @"
## Summary
``cli/src/commands/verify.rs`` is a stub. Implement it to fetch a registry record
via Stellar RPC and compare local hashes against on-chain values.

## File locations
- ``cli/src/commands/verify.rs``
- ``cli/src/commands/hash.rs``

## Context
The command should invoke ``stellar contract invoke --id \$REGISTRY_CONTRACT_ID -- get``
as a subprocess, parse the returned JSON, and compare the ``manifest_hash`` and ``wasm_hash``
fields against locally computed hashes.

## Acceptance criteria
- [ ] Fetches the registry record for the given publisher and scenario ID
- [ ] Hashes the local manifest and WASM if paths are provided via flags
- [ ] Prints a match/mismatch result for each hash field
- [ ] Exits non-zero if any hash does not match
- [ ] Warns if the record's TTL is below 100,000 ledgers
- [ ] ``cargo build -p sorobanlab`` passes
"@
  }

  @{
    title  = "[CLI] Add sorobanlab run command to execute experiment steps locally"
    labels = "cli,enhancement,advanced"
    body   = @"
## Summary
The CLI has no ``run`` command yet. Add it to execute the steps defined in a manifest
sequentially using the local Stellar CLI sandbox.

## File locations
- ``cli/src/main.rs``
- ``cli/src/commands/mod.rs``
- ``cli/src/commands/run.rs`` (new file)

## Context
Each step in the manifest has a ``command`` string. The ``run`` command should execute
these in order, capture stdout/stderr, and compare the output against
``expected_outcomes`` where a matching step index exists.

## Acceptance criteria
- [ ] Steps are executed in order; a non-zero exit code from any step aborts the run
- [ ] Output of each step is printed to the terminal
- [ ] Expected outcomes are checked; mismatches are reported as warnings (not hard failures)
- [ ] ``--step N`` flag runs only step N
- [ ] ``cargo build -p sorobanlab`` passes
"@
  }

  @{
    title  = "[CLI] Add sorobanlab hash command output to manifest wasm_hash field"
    labels = "cli,enhancement,good first issue"
    body   = @"
## Summary
After building a contract, developers need to populate the ``contract.wasm_hash`` field
in their manifest. Add a ``--write`` flag to ``sorobanlab hash`` that updates the
``contract.wasm_hash`` field in a specified manifest file in place.

## File locations
- ``cli/src/commands/hash.rs``

## Context
Add ``--write-to <manifest>`` flag. When set, after computing the hash, open the manifest
JSON, set ``contract.wasm_hash`` to the hex-encoded SHA-256, and write the file back.

## Acceptance criteria
- [ ] ``sorobanlab hash contract.wasm --write-to manifest.json`` updates ``contract.wasm_hash``
- [ ] The rest of the manifest is preserved exactly (no field reordering)
- [ ] If ``--write-to`` is not passed, behaviour is unchanged
- [ ] ``cargo test -p sorobanlab`` passes (add a unit test for the write path)
"@
  }

  @{
    title  = "[CLI] Add .sorobanlab.toml config file support"
    labels = "cli,enhancement,intermediate"
    body   = @"
## Summary
The CLI reads network config entirely from environment variables. Add support for a
``.sorobanlab.toml`` config file in the working directory that provides defaults for
``network``, ``registry_contract_id``, and ``source_account``.

## File locations
- ``cli/src/config.rs`` (new file)
- ``cli/src/main.rs``
- ``cli/src/commands/register.rs``
- ``cli/src/commands/verify.rs``

## Context
Config file values should be overridden by environment variables which in turn are
overridden by explicit CLI flags. Use ``toml`` crate for parsing.

## Acceptance criteria
- [ ] ``.sorobanlab.toml`` is read from the current working directory if present
- [ ] CLI flag > env var > config file precedence is respected
- [ ] Missing config file is silently ignored (not an error)
- [ ] ``cargo build -p sorobanlab`` passes
"@
  }

  @{
    title  = "[CLI] Write unit tests for the hash command"
    labels = "cli,testing,good first issue"
    body   = @"
## Summary
``cli/src/commands/hash.rs`` has no unit tests. Add tests that verify the SHA-256 output
matches known values for both hex and base64 output formats.

## File locations
- ``cli/src/commands/hash.rs``

## Context
Create a small temporary file with known content, run the hash function, and assert
the output matches the expected SHA-256 value. Test both ``Format::Hex`` and ``Format::Base64``.

## Acceptance criteria
- [ ] Test for hex format passes with a known SHA-256 value
- [ ] Test for base64 format passes with a known base64-encoded SHA-256 value
- [ ] Tests are in the ``#[cfg(test)]`` module in ``hash.rs``
- [ ] ``cargo test -p sorobanlab`` passes
"@
  }

  @{
    title  = "[CLI] Add shell completion generation to sorobanlab CLI"
    labels = "cli,enhancement,good first issue"
    body   = @"
## Summary
Add a ``sorobanlab completion <shell>`` subcommand that prints shell completion scripts
for bash, zsh, and fish, using clap's built-in completion generation.

## File locations
- ``cli/src/main.rs``
- ``cli/src/commands/mod.rs``
- ``cli/src/commands/completion.rs`` (new file)

## Context
clap provides ``clap_complete`` for generating completion scripts. Wire it up as a
subcommand so users can run ``sorobanlab completion bash >> ~/.bashrc``.

## Acceptance criteria
- [ ] ``sorobanlab completion bash`` prints a valid bash completion script
- [ ] ``sorobanlab completion zsh`` prints a valid zsh completion script
- [ ] ``sorobanlab completion fish`` prints a valid fish completion script
- [ ] ``cargo build -p sorobanlab`` passes
"@
  }

  # ── BATCH 5 : DOCS (8) ────────────────────────────────────────────────────

  @{
    title  = "[Docs] Write CLI usage guide with examples for all subcommands"
    labels = "docs,enhancement,good first issue"
    body   = @"
## Summary
There is no end-user guide for the ``sorobanlab`` CLI. Write a comprehensive usage
document covering all subcommands with example invocations.

## File locations
- ``docs/CLI.md`` (new file)
- ``README.md`` (add link to CLI.md)

## Context
Cover: ``validate``, ``hash``, ``register``, ``verify``, ``run``, and ``completion``.
For each command include: purpose, required flags, optional flags, example command, and expected output.

## Acceptance criteria
- [ ] ``docs/CLI.md`` exists and covers all implemented subcommands
- [ ] Each subcommand section includes at least one example invocation
- [ ] README links to ``docs/CLI.md`` under a 'CLI usage' heading
- [ ] No unverified claims about deployed contracts or security
"@
  }

  @{
    title  = "[Docs] Write experiment pack authoring guide"
    labels = "docs,enhancement,intermediate"
    body   = @"
## Summary
Contributors wanting to add new experiment packs need a step-by-step guide covering
manifest format, fixture contract conventions, and registration workflow.

## File locations
- ``docs/EXPERIMENT_PACKS.md`` (new file)
- ``README.md`` (add link)

## Context
The guide should walk through: creating a manifest, writing a fixture contract,
writing expected outcomes, running the experiment locally, and registering it
with the CLI. Reference the existing auth-require-auth-basic manifest as an example.

## Acceptance criteria
- [ ] ``docs/EXPERIMENT_PACKS.md`` exists and covers all steps above
- [ ] References ``experiments/authorization/auth-require-auth-basic/manifest.json`` as a worked example
- [ ] README links to the guide under 'Experiment packs'
- [ ] No implementation is required—documentation only
"@
  }

  @{
    title  = "[Docs] Add API reference documentation for the indexer REST API"
    labels = "docs,enhancement,good first issue"
    body   = @"
## Summary
The indexer API has no reference documentation. Write an API reference covering all
endpoints, query parameters, response shapes, and error codes.

## File locations
- ``docs/API.md`` (new file)
- ``README.md`` (add link)

## Context
Cover: ``GET /health``, ``GET /api/v1/scenarios``, ``GET /api/v1/scenarios/:publisher/:id``,
and ``GET /api/v1/scenarios/:publisher/:id/runs``. Document request params, example responses,
and error codes for each.

## Acceptance criteria
- [ ] ``docs/API.md`` exists and covers all implemented endpoints
- [ ] Each endpoint has a request example and a response example in JSON code blocks
- [ ] Error responses (400, 404, 429, 503) are documented
- [ ] README links to the API reference
"@
  }

  @{
    title  = "[Docs] Add manifest JSON schema file and document it"
    labels = "docs,enhancement,intermediate"
    body   = @"
## Summary
The manifest format is described in ``docs/PROJECT_SPEC.md`` but there is no machine-readable
JSON schema file. Add one so editors can validate manifests automatically.

## File locations
- ``experiments/manifest.schema.json`` (new file)
- ``docs/PROJECT_SPEC.md`` (add reference)
- ``experiments/authorization/auth-require-auth-basic/manifest.json`` (add \`\$schema\` field)

## Context
The schema should cover all required and optional fields documented in PROJECT_SPEC.md.
The CLI's ``validate`` command should reference this schema file.

## Acceptance criteria
- [ ] ``experiments/manifest.schema.json`` is a valid JSON Schema (draft-07 or later)
- [ ] All required fields from the spec are marked ``required``
- [ ] The example manifest passes validation against the schema (use a JSON schema validator)
- [ ] ``docs/PROJECT_SPEC.md`` references the schema file
"@
  }

  @{
    title  = "[Docs] Write local development setup guide for Windows, macOS, and Linux"
    labels = "docs,enhancement,intermediate"
    body   = @"
## Summary
The README quick-start is brief. Write a detailed setup guide that covers all three
operating systems, including common pitfalls for each platform.

## File locations
- ``docs/LOCAL_SETUP.md`` (new file)
- ``README.md`` (link to it)

## Context
Cover: installing Rust with rustup, adding the wasm32v1-none target, installing Stellar CLI,
installing Node.js and pnpm, cloning the repo, running tests, and running the web and indexer locally.
Note Windows-specific issues (e.g. line endings, PATH) where relevant.

## Acceptance criteria
- [ ] ``docs/LOCAL_SETUP.md`` has sections for Windows, macOS, and Linux
- [ ] Each section lists exact commands to run
- [ ] Common error messages and their fixes are documented
- [ ] README links to the guide
"@
  }

  @{
    title  = "[Docs] Add contract interaction examples to CONTRACTS.md"
    labels = "docs,enhancement,good first issue"
    body   = @"
## Summary
``docs/CONTRACTS.md`` documents the contract interface but does not show how to call
each function using the Stellar CLI. Add CLI invocation examples for every function.

## File locations
- ``docs/CONTRACTS.md``

## Context
For each function (``initialize``, ``register``, ``update``, ``update_status``, ``get``, ``get_status``),
add a Stellar CLI example using the deployed testnet contract ID from ``docs/deployment-record.md``.

## Acceptance criteria
- [ ] Each contract function has a Stellar CLI example in a code block
- [ ] Examples use the real testnet contract ID ``CDDVDN7I5JIQZSB624AJSVSCOGM44557BO3OCP5ENKUOCJININI6NB3U``
- [ ] Examples include placeholder values for address and hash arguments
- [ ] No unverified claims about function behaviour
"@
  }

  @{
    title  = "[Docs] Add indexer setup and configuration guide"
    labels = "docs,enhancement,good first issue"
    body   = @"
## Summary
There is no guide for setting up and running the indexer locally. Write one covering
PostgreSQL setup, running migrations, configuring environment variables, and starting the service.

## File locations
- ``docs/INDEXER_SETUP.md`` (new file)
- ``README.md`` (add link)

## Context
Walk through: installing PostgreSQL, creating a database, copying .env.example, running
``pnpm --filter @sorobanlab/indexer migrate``, and starting with ``pnpm --filter @sorobanlab/indexer dev``.

## Acceptance criteria
- [ ] ``docs/INDEXER_SETUP.md`` covers all steps above
- [ ] Every environment variable in ``.env.example`` is explained
- [ ] Common errors (wrong DB URL, missing REGISTRY_CONTRACT_ID) are documented
- [ ] README links to the guide
"@
  }

  @{
    title  = "[Docs] Create CHANGELOG.md and document initial release"
    labels = "docs,enhancement,good first issue"
    body   = @"
## Summary
The project has no CHANGELOG. Add one following the Keep a Changelog format and document
the initial release (registry deployment, 12 unit tests passing, first experiment manifest).

## File locations
- ``CHANGELOG.md`` (new file)
- ``README.md`` (add link)

## Context
Follow https://keepachangelog.com format. The initial entry should be under ``[Unreleased]``
until a version tag is cut. Document: Added (registry contract, CLI scaffold, indexer API stub,
Next.js dashboard, testnet deployment).

## Acceptance criteria
- [ ] ``CHANGELOG.md`` exists with correct Keep a Changelog structure
- [ ] Initial entry lists the key additions from the first commit
- [ ] README links to the changelog
"@
  }

  # ── BATCH 6 : CI / INFRA (6) ──────────────────────────────────────────────

  @{
    title  = "[CI] Fix GitHub Actions workflow to install Stellar CLI before contract build"
    labels = "ci,bug,intermediate"
    body   = @"
## Summary
``.github/workflows/ci.yml`` runs ``stellar contract build`` but does not install
Stellar CLI first. The CI runner will not have it pre-installed, causing the step to fail.

## File locations
- ``.github/workflows/ci.yml``

## Context
Add a step before the build step that installs Stellar CLI 30.x using the official
installation method (``cargo install stellar-cli --version 30.0.1 --locked`` or the
published binary). Cache the installation to avoid re-downloading on every run.

## Acceptance criteria
- [ ] CI workflow installs Stellar CLI 30.0.1 before the build step
- [ ] The installation is cached using ``actions/cache`` keyed on the CLI version
- [ ] ``stellar contract build`` step succeeds in CI
- [ ] CI workflow YAML is valid (passes ``actionlint`` if available)
"@
  }

  @{
    title  = "[CI] Add cargo clippy and fmt check steps to CI workflow"
    labels = "ci,enhancement,good first issue"
    body   = @"
## Summary
``.github/workflows/ci.yml`` runs ``cargo test`` but does not enforce formatting or
clippy lints. Add both checks so PRs that introduce warnings are blocked.

## File locations
- ``.github/workflows/ci.yml``

## Context
Add two steps to the ``contracts`` job:
1. ``cargo fmt --all -- --check``
2. ``cargo clippy --all-targets -- -D warnings``

Both should run before tests.

## Acceptance criteria
- [ ] ``cargo fmt --check`` step is added and fails the job on formatting violations
- [ ] ``cargo clippy -- -D warnings`` step is added and fails the job on any warning
- [ ] Steps run before ``cargo test``
- [ ] CI YAML is valid
"@
  }

  @{
    title  = "[CI] Add pnpm cache to the web CI job"
    labels = "ci,enhancement,good first issue"
    body   = @"
## Summary
The ``web`` job in ``.github/workflows/ci.yml`` runs ``pnpm install`` without caching.
Every CI run re-downloads all Node dependencies, slowing the pipeline unnecessarily.

## File locations
- ``.github/workflows/ci.yml``

## Context
Use ``actions/cache`` with the pnpm store directory as the cache path, keyed on a hash
of all ``package.json`` and lockfile paths in the repository.

## Acceptance criteria
- [ ] pnpm store is cached between CI runs
- [ ] Cache key includes a hash of ``**/package.json`` and the pnpm lockfile
- [ ] A cache miss triggers a full ``pnpm install``; a cache hit skips it
- [ ] CI YAML is valid
"@
  }

  @{
    title  = "[CI] Add contract build artifact upload to CI workflow"
    labels = "ci,enhancement,intermediate"
    body   = @"
## Summary
After ``stellar contract build`` succeeds in CI, the compiled WASM files are discarded.
Upload them as build artifacts so they can be downloaded and verified without re-building.

## File locations
- ``.github/workflows/ci.yml``

## Context
Use ``actions/upload-artifact`` to upload ``target/wasm32v1-none/release/*.wasm`` after
the build step. Set a retention period of 7 days.

## Acceptance criteria
- [ ] WASM artifacts are uploaded after a successful build
- [ ] Artifact name includes the git SHA for traceability
- [ ] Retention is set to 7 days
- [ ] CI YAML is valid
"@
  }

  @{
    title  = "[CI] Add GitHub Actions workflow for automated dependency updates"
    labels = "ci,enhancement,good first issue"
    body   = @"
## Summary
Add a Dependabot configuration so GitHub automatically opens PRs when Rust crate,
npm package, and GitHub Actions dependencies have new versions.

## File locations
- ``.github/dependabot.yml`` (new file)

## Context
Configure Dependabot for three ecosystems: ``cargo`` (weekly), ``npm`` (weekly),
and ``github-actions`` (weekly). Group minor and patch updates into a single PR per ecosystem.

## Acceptance criteria
- [ ] ``.github/dependabot.yml`` exists with entries for cargo, npm, and github-actions
- [ ] Update schedule is weekly for all ecosystems
- [ ] Minor and patch updates are grouped per ecosystem
- [ ] File is valid Dependabot v2 syntax
"@
  }

  @{
    title  = "[CI] Add contract test snapshot review step to CI"
    labels = "ci,enhancement,intermediate"
    body   = @"
## Summary
The contract test suite generates snapshot JSON files under ``contracts/*/test_snapshots/``.
If a code change alters contract behaviour, the snapshots will diff but CI will not catch it
unless snapshots are committed and checked.

## File locations
- ``.github/workflows/ci.yml``
- ``.gitignore``

## Context
Ensure snapshot files are committed (remove them from .gitignore if present). Add a CI step
after tests that runs ``git diff --exit-code contracts/*/test_snapshots/`` to fail the build
if snapshots have changed without being committed.

## Acceptance criteria
- [ ] Snapshot JSON files are tracked in git (not in .gitignore)
- [ ] CI step fails if snapshot files are modified by the test run
- [ ] Developers are instructed in CONTRIBUTING.md to commit updated snapshots when behaviour changes intentionally
- [ ] CI YAML is valid
"@
  }

  # ── BATCH 7 : TESTING (4) ─────────────────────────────────────────────────

  @{
    title  = "[Testing] Add end-to-end test for scenario registration flow using CLI and testnet"
    labels = "testing,advanced"
    body   = @"
## Summary
There are no end-to-end tests that exercise the full flow: build a fixture contract,
register it with the CLI against testnet, and verify the registry record matches.

## File locations
- ``tests/e2e/register_and_verify.sh`` (new file)
- ``docs/TESTING.md`` (new file documenting how to run e2e tests)

## Context
The test script should:
1. Build the auth-fixtures contract
2. Run ``sorobanlab register`` with the manifest
3. Run ``sorobanlab verify`` and assert it exits 0
This requires a funded testnet account; document the prerequisites clearly.

## Acceptance criteria
- [ ] Script exits 0 when registration and verification succeed end-to-end
- [ ] Script exits non-zero with a clear message if any step fails
- [ ] ``docs/TESTING.md`` explains prerequisites and how to run the script
- [ ] Script is not run in CI automatically (requires a funded account); documented as manual
"@
  }

  @{
    title  = "[Testing] Add unit tests for the indexer poller event decoder"
    labels = "testing,backend,intermediate"
    body   = @"
## Summary
Once the poller's event decoder is implemented, it needs unit tests that exercise
the XDR decoding logic against sample event payloads without requiring a live RPC connection.

## File locations
- ``indexer/src/poller.ts``
- ``indexer/src/__tests__/poller.test.ts`` (new file)

## Context
Capture a sample raw event payload from the Stellar RPC (or construct one that matches
the registry contract event schema) and write tests that verify the decoder extracts
the correct publisher, scenario_id, version, manifest_hash, and wasm_hash fields.

## Acceptance criteria
- [ ] At least one test for a register event decodes all fields correctly
- [ ] At least one test for an update_status event decodes publisher and status correctly
- [ ] A malformed payload causes a handled error, not an unhandled exception
- [ ] Tests run with ``pnpm test`` and pass
"@
  }

  @{
    title  = "[Testing] Add property-based tests for manifest validation in the CLI"
    labels = "testing,cli,advanced"
    body   = @"
## Summary
The CLI manifest validator has only a few hand-written test cases. Add property-based tests
using the ``proptest`` crate to verify that the validator handles arbitrary input safely.

## File locations
- ``cli/src/commands/validate.rs``
- ``cli/Cargo.toml`` (add proptest dev-dependency)

## Context
Generate random strings for every string field in the manifest and verify that:
1. The validator never panics (it may return an error)
2. A manifest with all fields valid according to the schema always passes
3. Removing any required field always fails

## Acceptance criteria
- [ ] ``proptest`` is added as a dev-dependency in ``cli/Cargo.toml``
- [ ] At least one property test covers the no-panic invariant
- [ ] At least one property test covers required-field removal
- [ ] ``cargo test -p sorobanlab`` passes
"@
  }

  @{
    title  = "[Testing] Add smoke test script to verify testnet deployment is live"
    labels = "testing,good first issue"
    body   = @"
## Summary
Add a lightweight smoke test script that calls ``get_version`` on the deployed registry
contract and asserts the response is ``1``, confirming the testnet deployment is healthy.

## File locations
- ``scripts/smoke-test.sh`` (new file)
- ``docs/TESTING.md`` (document the script)

## Context
The script should run ``stellar contract invoke`` against the testnet contract ID
in ``docs/deployment-record.md`` and check the output. It should require no funded account
since ``get_version`` is a read-only call.

## Acceptance criteria
- [ ] Script calls ``get_version`` on ``CDDVDN7I5JIQZSB624AJSVSCOGM44557BO3OCP5ENKUOCJININI6NB3U``
- [ ] Script exits 0 when the response is ``1``
- [ ] Script exits non-zero with a message if the call fails or returns an unexpected value
- [ ] ``docs/TESTING.md`` documents how to run it
"@
  }

)

$total = $issues.Count
Write-Host "Creating $total issues in SorobanLab/SorobanLab..."

for ($i = 0; $i -lt $issues.Count; $i++) {
  $issue = $issues[$i]
  $num   = $i + 1
  Write-Host "[$num/$total] $($issue.title)"

  gh issue create `
    --repo   $REPO `
    --title  $issue.title `
    --label  $issue.labels `
    --body   $issue.body 2>&1 | Tee-Object -Variable result

  if ($LASTEXITCODE -ne 0 -and $result -notmatch "https://github.com") {
    Write-Warning "Issue may have failed: $result"
  }

  # Small pause to avoid secondary rate limits
  Start-Sleep -Milliseconds 500
}

Write-Host ""
Write-Host "Done. Run: gh issue list --repo $REPO --limit 100"
