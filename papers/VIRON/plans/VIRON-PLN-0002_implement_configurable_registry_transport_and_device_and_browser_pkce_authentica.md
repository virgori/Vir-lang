---
id: "VIRON-PLN-0002"
type: "PLAN"
domain: "VIRON"
title: "Implement configurable registry transport and device and browser PKCE authentication"
status: "COMPLETED"
created: "2026-11-20"
updated: "2026-11-20"
owners: []
components: []
related:
  issues:
    - "VIRON-ISS-0004"
  plans: []
  reports:
    - "VIRON-RPT-0002"
supersedes: null
superseded_by: null
tags: []
---

# VIRON-PLN-0002 — Implement configurable registry transport and device and browser PKCE authentication

## 1. Objective
Allow a deployment to supply registry/OAuth endpoints and use both web login
flows without rewriting the Viron client.

## 2. Source Issues
- VIRON-ISS-0004.

## 3. Scope
### In Scope
Native Vir configuration/transport, device grant, browser PKCE, private token
storage and refresh, registry query/upload adapters, CLI/help and tests.
### Out of Scope
Implementing the registry/identity server, redefining draft SPECs, remote
resolution/installation, or repairing the whole existing local package manager.

## 4. Current Architecture
The audited native CLI includes process, registry and package fragments under
tools/viron/module.list. Registry operations print fixed messages and have no
real HTTP client or OAuth lifecycle. Existing process/packaging buffers and
syscalls require an audit before reuse for credential-bearing operations.

## 5. Proposed Architecture
Compose separate web platform, codec, config, HTTP, auth, browser and command
modules. Supply full endpoint configuration. Curl provides TLS HTTP without a
shell; OpenSSL provides S256 through private stdin/file input. Native POSIX
sockets provide the loopback callback. Store credentials in a restricted auth
directory and atomically replace them after validating token responses.

## 6. Design Decisions
### Decision 1
Use standard public-client device and browser authorization grants, no embedded
client secret. The user explicitly selected both flows.
### Decision 2
Require configured full search/publish URLs, because no active server contract
specified those paths. Document an explicit JSON-query/raw-archive adapter.
### Decision 3
Keep runtime logic in Vir. Curl/OpenSSL are subprocess dependencies invoked by
argument vector, never a shell. Node is used only as a black-box test server.
### Decision 4
Protect credentials with owner/mode checks, private request files and endpoint
binding. Reject redirects, malformed tokens and unsafe plaintext endpoints.

## 7. Implementation Plan
### Phase 1 — Configuration and transport
Add web modules and exact module.list entries, fail-closed CLI parsing, HTTPS
validation, private workspaces, timeouts and response budgets.
### Phase 2 — Authorization
Implement device polling/error states and native loopback callback with PKCE,
state, deadlines, private credentials, rotation, logout and CI token fallback.
### Phase 3 — Registry adapters
Replace canned search/publish output with real requests. Validate publication
input accurately and keep mutations explicit.
### Phase 4 — Verification and delivery
Register local-server black-box tests, run native builds/optimization coverage,
bump Viron's independent version once, document provider/server requirements,
and report evidence with separate follow-ups for independent legacy defects.

## 8. Compatibility
Existing local commands remain dispatched normally. Stub publish behavior is
replaced by an explicit --archive input. Configuration/credential formats are
new and documented. No compiler ABI or language SPEC changes are planned.

## 9. Migration
Run config init, edit service endpoints/client registration, then log in.
Existing callers relying on unconditional publish --dry-run success must supply
an archive and valid publish URL.

## 10. Validation Plan
Use a real local HTTP/OAuth provider, verify wire fields and PKCE hash, negative
states, secret redaction, permissions, configuration changes, refresh, upload
bytes, long inputs and policy errors. Compile O0/O3 through the repository
runner. Verify independent version and canonical build provenance.

## 11. Risks
External OAuth registrations and wire adapters must match the documented
contract. TLS/tool dependencies can be absent: report nonzero diagnostics.
Legacy local package behavior must not be promoted to verified remote behavior.

## 12. Rollback Strategy
Remove the new web dispatch/includes and restore the earlier CLI implementation
with its matching version metadata/build artifact. Do not delete user credentials
or unrelated workspace changes as part of rollback.

## 13. Exit Criteria
- [x] implementation and registered test suite;
- [x] independent version/build and documentation;
- [x] accepted REPORT with evaluated criteria and reproducible current evidence.

## 14. Related Papers
- VIRON-ISS-0004; VIRON-RPT-0002.

## 15. Revision History
| Date | Change |
|---|---|
| 2026-11-20 | Recorded audited architecture, dual-flow decision, implementation phases and validation plan. |
| 2026-11-20 | Completed with ACCEPTED VIRON-RPT-0002 and evaluated client-scope acceptance criteria. |
