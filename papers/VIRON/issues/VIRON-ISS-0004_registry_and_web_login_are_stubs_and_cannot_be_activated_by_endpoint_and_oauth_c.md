---
id: "VIRON-ISS-0004"
type: "ISSUE"
domain: "VIRON"
title: "Registry and web login are stubs and cannot be activated by endpoint and OAuth configuration"
status: "CLOSED"
severity: "S2"
priority: "P2"
created: "2026-11-20"
updated: "2026-11-20"
owners: []
components: []
related:
  issues:
    - "VIRON-ISS-0005"
    - "VIRON-ISS-0006"
  plans:
    - "VIRON-PLN-0002"
  reports:
    - "VIRON-RPT-0002"
supersedes: null
superseded_by: null
tags: []
---

# VIRON-ISS-0004 — Registry and web login are stubs and cannot be activated by endpoint and OAuth configuration

## 1. Summary
CONFIRMED: the native CLI had no configuration/login commands and registry search
and dry-run functions printed hardcoded results. Supplying real web URLs and a
public OAuth client could not activate registry operations.

## 2. Context
The user requested deployment-ready web configuration and selected both device
and external-browser login. VIRON-SPC-0004/0005 remain DRAFT; they do not define
search/publish wire routes or an active OAuth contract.

## 3. Expected Behavior
Explicit endpoint configuration enables real requests and both standard public
client OAuth flows. Credentials remain private, failed requests fail closed,
and local validation does not claim server acceptance.

## 4. Actual Behavior
Before implementation, reg_search printed three sample packages, publish dry
run asserted manifest/archive/checksum checks without executing them, and
production publish unconditionally failed. There was no login command.

## 5. Reproduction
Before implementation: inspect tools/viron/src/registry/registry.vri and run
viron publish --dry-run in an empty directory; it printed successful checks.
The registered regression now requires this command to fail without an archive.

## 6. Evidence
- tools/viron/src/main.vri previously dispatched only stub publication.
- Registry implementation was 29 lines of fixed output.
- tests/viron_web/integration.cjs exercises the actual native executable against
  a real loopback HTTP/OAuth server, including rejection and cleanup paths.
- VIRON-RPT-0002 records completed verification and deployment limitations.

## 7. Scope
### Affected
Viron web configuration, device authorization, browser loopback PKCE, credential
storage, refresh, search, metadata inspection and explicit archive upload.
### Not affected / Unknown
No registry server, remote solver/install trust chain, or compiler change.
Production-provider integration and other-host runtime verification require the
actual deployment. Legacy packaging/process defects have separate issues.

## 8. Impact
Users could not connect an independently deployed registry/identity service.
Hardcoded success output also misrepresented validation.

## 9. Preliminary Analysis
- CONFIRMED: configuration and OAuth implementations were absent.
- CONFIRMED: sample search/dry-run results were independent of project contents.
- NOT_VERIFIED: compatibility with any unspecified production identity provider.

## 10. Acceptance Criteria
- [x] Configurable URLs/client ID/scope; real HTTP; no canned registry results.
- [x] Device grant and browser authorization code with PKCE S256 and state.
- [x] Private configuration-bound credentials, refresh rotation, local logout,
  CI environment tokens and diagnostics/argv secret protection.
- [x] Explicit archive upload; useful dry run with accurately stated limits;
  failed HTTP/auth responses propagate nonzero, without mutation retries.
- [x] Registered black-box tests at O0/O3, independent version/build provenance,
  setup documentation and accepted verification evidence before closure.

## 11. Related Papers
- VIRON-PLN-0002; VIRON-RPT-0002.
- VIRON-ISS-0005 tracks the existing archive generator; VIRON-ISS-0006 tracks
  legacy process/environment behavior. The web implementation bypasses both.

## 12. Revision History
| Date | Change |
|---|---|
| 2026-11-20 | Recorded stub evidence and implementation scope; linked plan/report and independent legacy defects; implementation entered verification. |
| 2026-11-20 | Resolved after registered regressions, accepted verification report, matching 2.1.0 build provenance and documented server/target limits. |
| 2026-11-20 | Closed against ACCEPTED VIRON-RPT-0002 after all acceptance criteria and registered current-tree verification passed; legacy follow-ups remain OPEN. |
