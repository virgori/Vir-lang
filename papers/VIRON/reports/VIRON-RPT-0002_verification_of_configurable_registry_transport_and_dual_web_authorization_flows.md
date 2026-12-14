---
id: "VIRON-RPT-0002"
type: "REPORT"
domain: "VIRON"
title: "Verification of configurable registry transport and dual web authorization flows"
status: "ACCEPTED"
created: "2026-11-20"
updated: "2026-11-20"
owners: []
components: []
related:
  issues:
    - "VIRON-ISS-0004"
    - "VIRON-ISS-0005"
    - "VIRON-ISS-0006"
  plans:
    - "VIRON-PLN-0002"
  reports: []
supersedes: null
superseded_by: null
tags: []
---

# VIRON-RPT-0002 — Verification of configurable registry transport and dual web authorization flows

## 1. Executive Summary
Implemented Viron 2.1.0 web configuration, real registry HTTP adapters, OAuth
device authorization and external-browser authorization code with PKCE S256.
VIRON-ISS-0004 is the closure target. Independent legacy defects were captured
as OPEN VIRON-ISS-0005 and VIRON-ISS-0006; neither is reported fixed here.

## 2. Source Issues
- VIRON-ISS-0004: registry/authentication implementation and verification.
- VIRON-ISS-0005/0006: follow-up intake and evidence only, not closure targets.

## 3. Source Plans
- VIRON-PLN-0002.

## 4. Implementation Summary
Added eight canonical web modules and their exact project registry mappings.
Configuration supplies registry/search/publish and OAuth endpoint URLs, public
client ID, scope and explicit timeout/size policies. Device flow handles
pending, slowdown, denial and expiry. Browser flow binds an ephemeral literal
loopback listener before producing the authorization URL and checks state,
callback path, duplicate parameters and PKCE exchange fields.

Validated tokens are atomically persisted in a private file bound to registry,
publish URL, OAuth endpoints, client ID and scope. Publication refreshes an
expiring token, supports refresh rotation and environment credentials, and
never retries a failed mutation automatically. Logout is explicitly local.

## 5. Changes by Component
### tools/viron/src/web
- platform/socketAbi: correct libc child execution, inherited environment,
  secure file creation, owner/mode checks, clock/random/socket boundaries and
  asynchronous desktop opener launch. Foreign send/recv are selectively aliased
  so call sites retain C binding identity rather than invoke Vir intrinsics.
- codec: form/query encoding, base64url and UTF-8/JSON validation. String storage
  is sized per token; root duplicate detection uses an input-sized hash table.
  Coverage includes 12,000 fields and a 70 KiB key, without entry ceilings.
- config/http: documented web.conf and environment overrides, curl TLS
  verification, disabled curlrc/redirects, private secret-bearing configuration
  and payload files, explicit transport/JSON budgets and cleanup.
- auth/browser/command: both OAuth flows, validated credential lifecycle,
  fail-closed CLI options, state/PKCE checks, status and local logout.
### tools/viron/src/registry/registry.vri
Replaced all canned search/dry-run outputs. Search and metadata return actual
JSON responses. Publication uploads the exact caller-selected archive bytes.
Dry run truthfully checks existence, frame magic and URL only.
### tools/viron/src/main.vri and cli/cli.vri
Added web dispatch/help and removed the former stub publish branch. Existing
local command implementations and unrelated workspace edits were preserved.
### Tests, documentation and version
Added tests/test_viron_web.sh, native POSIX platformContract.vri, black-box
integration.cjs and the WEB.md setup/server guide. Bumped the independent Viron
version once to 2.1.0 for VIRON-ISS-0004 and rebuilt canonical bin/viron.

## 6. Deviations from Plan
- Legacy package creation is not used as a publish gate. A reproduced 2.5 MB
  source omission is tracked by VIRON-ISS-0005; publish requires a prepared
  archive rather than claiming that generator produces a verified package.
- Initial reuse of raw process helpers exposed a Darwin fork result problem.
  The web runner uses libc fork/waitpid/execv instead; legacy callers and bounded
  environment collection remain under VIRON-ISS-0006.
- Search/publish routes were unspecified in the draft proposal. Full URLs and
  an explicit JSON-query/raw-archive adapter are documented; no guessed
  production route or registry server is claimed.

## 7. Verification
### Registered regressions
Registration: run_tests.sh focused mode viron-web and run_group_3 both invoke
bash tests/test_viron_web.sh. The focused mode was used for this tool-specific
closure gate; the complete compiler group 3 and full repository suite were not
run as part of this change.

Command: ./run_tests.sh viron-web.
Native host: macOS arm64, compiler virc 2026.2.38.
At each of O0 and O3: 56/56 black-box HTTP/OAuth cases PASS, 0 failed/blocked,
plus the real-child/detached-launch platform contract PASS. The native CLI is
compiled afresh into a private temporary directory for every optimization.
The runner removes previous binaries and requires fresh executable artifacts.
Current local log: /private/tmp/viron-web-final.log.

### Shipped binary and independent checks
- node tests/viron_web/integration.cjs ./bin/viron: O1 release binary,
  56/56 PASS, 0 failed/blocked; log /private/tmp/viron-web-release-test.log.
- python3 tools/build_viron.py: exit 0. This is the maintained repository
  build/provenance workflow; there is no equivalent native build-metadata
  workflow in this checkout. Python is not a CLI runtime dependency.
- bin/viron --version: 2.1.0. python3 tools/bump_viron_version.py --check:
  synchronized, exit 0. The minor bump was applied exactly once.
- SHA-256 of binary:
  69661a79fe5d629b48c800a5e8e8732919bf557168256308097d2fa6d2f83555.
- Compiler SHA-256:
  cae529776d041a6ee2d4bc4950f25ae9033b8a2e00631509859ae65661141a35.
- Independently recomputed all 25 canonical source hashes, compiler and binary
  hashes against bin/viron.build.json: match; build exitCode=0, optimization=1.
- Real main entry --check from repository root and /private/tmp with absolute
  compiler/source paths: exit 0, zero diagnostics. No resolver implementation
  or compiler registry was changed.
- bash -n run_tests.sh tests/test_viron_web.sh; node --check integration.cjs;
  scoped git diff --check: exit 0.
- Negative runner control: VIRC=/usr/bin/true VIRON_TEST_OPT_LEVELS=-O0
  ./run_tests.sh viron-web exits 1 with 'Compiler produced no fresh Viron
  executable'. Successful compiler exit alone cannot produce a suite pass.

### Regression scope
VIRON-WEB-001..013 cover configuration, real wire data, HTTPS rejection of an
untrusted certificate, missing endpoints, HTTP errors and offline behavior.
014..031 cover private credentials, real polling timing, all OAuth error cases,
malformed/duplicate/wrong-type JSON, token growth and login deadlines.
032..036 verify callback/state/PKCE and denial with real native loopback sockets.
037..043 verify honest dry run, exact 2.5 MB upload bytes, non-retried failures,
redirect protection, configuration invalidation and token rotation/rejection.
044..056 verify permissions/symlinks, response/key/field growth, JSON policies,
UTF-8, timeout, environment tokens and live process argv/file permissions.
No test substitutes a source grep or canned CLI response for these executions.

### Governance
./paper registry --check and ./paper validate passed with 630 production
papers and 3 example papers. No new Python verification files were introduced.
The inventory still includes pre-existing Python test/measurement scripts;
this report does not claim that unrelated migration is complete.

## 8. Acceptance Criteria
VIRON-ISS-0004:
- [x] Configurable URLs/client ID/scope and actual HTTP: WEB-001..013,038.
- [x] Both web login flows: WEB-014..036; mock verifies S256 from the actual
  verifier and exact callback redirect URI before issuing tokens.
- [x] Credential storage, refresh/rotation, logout, CI tokens and secret
  protection: WEB-014,030,041..046,055..056 and platform contract.
- [x] Real archive upload, accurate dry-run scope and failure propagation:
  WEB-037..043; no mutation retry or redirect-following occurs.
- [x] Registered native tests, documented setup and independent version/build
  evidence: owning focused runner, release-binary test and provenance checks.

## 9. Known Limitations
- No production URLs or OAuth client registration were supplied. The actual
  provider must enable these public-native-client grants and dynamic loopback
  ports. Production service integration has NOT been verified.
- No registry server, remote dependency solver/install path or download trust
  chain is implemented by this change. Server-side publication must validate
  archives, authorization, checksum and version policies.
- Dry run validates frame magic and URL, not archive contents or server rights.
- Credentials are a permission-protected plaintext file store, not a keychain.
  Normal exits clean workspaces; forced termination can leave private files.
- Runtime verification is macOS arm64 only. Linux execution, Windows, other
  targets and O2 were not certified. Actual automatic system-browser launch
  was not exercised; callback/PKCE used --no-browser and detached launch has
  a separate real-process contract.
- VIRON-ISS-0005/0006 remain OPEN and affect legacy local paths. The broad
  VIRON-ISS-0003 status is not changed by this report.

## 10. Remaining Work
Deploy/register an identity provider and registry matching tools/viron/WEB.md,
then perform production integration. Independent local package/process repairs
remain tracked by VIRON-ISS-0005/0006 and are not hidden by a closure claim.

## 11. Conclusion
READY_FOR_CLOSE

This conclusion applies to VIRON-ISS-0004 within its documented client scope.
It does not close the follow-up defects or certify unspecified servers/targets.

## 12. Related Papers
- VIRON-ISS-0004; VIRON-PLN-0002.
- VIRON-ISS-0005; VIRON-ISS-0006.
- VIRON-SPC-0004 and VIRON-SPC-0005 remain DRAFT; no SPEC was edited.

## 13. Revision History
| Date | Change |
|---|---|
| 2026-11-20 | Recorded native client implementation, dual-flow/local-server verification, version/hash evidence, explicit deployment limits and independent legacy follow-ups. |
| 2026-11-20 | Accepted after current-tree focused gate exit 0 (56/56 plus native process contract at each O0/O3), release O1 56/56, provenance/version checks and clean VPS validation. |
