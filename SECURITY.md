# Security Policy

## Scope

SorobanLab is an educational and developer-infrastructure project. It is **not audited** and must not be treated as a production security scanner, a guarantee that a contract is safe, or a reference implementation for production systems.

The security policy covers:
- The scenario registry contract (`contracts/scenario-registry/`)
- The SorobanLab CLI (`cli/`)
- The indexer and API (`indexer/`)
- The Next.js dashboard (`web/`)

Third-party dependencies are outside this scope. Report dependency vulnerabilities to their respective maintainers.

---

## Supported versions

Only the latest commit on the `main` branch is supported. There are no stable release versions yet.

---

## Reporting a vulnerability

**Do not open a public GitHub issue for security vulnerabilities.**

Sensitive reports disclosed publicly before a fix is available could be exploited before users can protect themselves.

To report a vulnerability:

1. Email the maintainers at the address listed in the repository's GitHub profile, or use [GitHub's private security advisory feature](https://docs.github.com/en/code-security/security-advisories/guidance-on-reporting-and-writing/privately-reporting-a-security-vulnerability) to open a private advisory.
2. Include:
   - A description of the vulnerability and its potential impact.
   - Steps to reproduce or a proof-of-concept (do not include live exploit code that could cause harm if intercepted).
   - The component and version/commit hash affected.
   - Any mitigations you are aware of.
3. You will receive an acknowledgement within 5 business days.

---

## What to report

Report issues that could:
- Allow an unauthorized account to register, update, or deprecate another publisher's scenario record
- Allow an attacker to forge manifest or WASM hashes in the registry
- Allow command injection or path traversal in the CLI
- Expose private keys, seed phrases, or secrets through logs, error messages, or API responses
- Allow the indexer or API to serve tampered provenance data

---

## What not to report

The following are known limitations, not vulnerabilities:

- **Testnet funds have no real value.** Attacks on funded Testnet accounts are out of scope.
- **The contracts are not audited.** General smart-contract risk warnings are not actionable security reports.
- **The dashboard is read-only.** It holds no credentials and cannot submit transactions.
- **Denial-of-service attacks against Stellar Testnet.** These are outside our control.

---

## Disclosure policy

Once a fix is ready and deployed:

1. The fix is committed to `main` with a clear commit message.
2. A GitHub security advisory is published describing the vulnerability, its impact, and the fix.
3. Credit is given to the reporter unless they prefer to remain anonymous.

The goal is to disclose within 90 days of the report. If a fix requires longer, the reporter will be informed.

---

## No bug bounty

SorobanLab does not currently offer a bug bounty programme.

---

## Security considerations for contributors

- Never commit private keys, seed phrases, funded account credentials, or `.env` files.
- Use `.env.example` to document required variables with safe placeholder values.
- Do not log or print private keys or secrets anywhere in the codebase.
- Do not claim that the contracts or CLI are audited or production-ready.
- If you discover a vulnerability while contributing, follow the reporting process above rather than committing a fix without disclosure.
