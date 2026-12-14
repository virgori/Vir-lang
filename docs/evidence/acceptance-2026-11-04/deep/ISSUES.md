# Rà soát sâu 35 ISS còn lại — 2026-11-04

Đây là kết luận kiểm tra, không phải thay đổi trạng thái paper. Mã compiler/runtime, SPEC, bin/virc và trạng thái ISS/REPORT được giữ nguyên.

**2 ISS đủ bằng chứng trong phạm vi đã định: STLB-ISS-0002 và STLB-ISS-0033. 8 ISS sửa lỗi biên dịch đã được xác nhận nhưng còn gate nghiệm thu bị chặn. 25 ISS cần làm tiếp.**

Bốn blocker từ lần kiểm tra trước (STLB-ISS-0046, VIRC-ISS-0036, IVIR-ISS-0003, VIR-ISS-0010) vẫn là công việc riêng, không được coi đã qua.

Các mục bên dưới đối chiếu từng acceptance criterion hiện tại. PASS = có bằng chứng tương ứng; PARTIAL/NOT_VERIFIED/BLOCKED không phải là nghiệm thu. Checkbox trong paper không được dùng làm bằng chứng độc lập.

Chi tiết máy đọc được: [issues.json](issues.json). Lệnh, kết quả chạy và hướng giao việc: [HANDOFF.md](HANDOFF.md).

Fixed point của source hiện tại: stage2 == stage3 (SHA-256 bằng nhau).

## IVIR-ISS-0002 — NEEDS_WORK

session_create with a non-null output and max_len=0 writes into that output and commits the session anyway. Positive session/cookie/CSRF tests pass O0–O3, but they do not prove checked output bounds, injected RNG failure, independent cryptographic known answers, or real HTTP CSRF/session wiring.

Việc cần làm:

- Validate output capacity before committing create/regenerate operations; return an observable size error instead of silently truncating IDs.
- Use the verified stdlib SHA/HMAC/CSPRNG provider or track the framework-local duplicate implementation through an explicit open boundary issue.
- Add known-answer vectors, entropy fault injection, fixation/login/logout/TTL/cookie policy tests through actual app routes, and session-bound CSRF request tests.
- Audit configuration/token/session buffer ownership and failure cleanup; do not infer constant-time machine code from source comparisons alone.

Đối chiếu tiêu chí:

1. **PARTIAL** — Use checked stdlib cryptographic randomness for session IDs, define entropy and propagate entropy-source failure.
2. **PARTIAL** — Replace FNV signatures with a reviewed MAC contract, checked decoding, key rotation and constant-time verification; reject legacy signatures by default or document a bounded migration.
3. **PARTIAL** — Define rotation on login/privilege changes, invalidation/logout, TTL, secure cookie attributes and session-fixation protection.
4. **PARTIAL** — Implement CSRF protection for applicable unsafe cookie-authenticated requests, including token/session binding and documented exclusions.
5. **PARTIAL** — Test tampering, malformed encodings, expiration, fixation, replay policy, missing/wrong CSRF tokens and RNG failure.
6. **FAIL** — Keep generic crypto in stdlib and framework policy in InterVir; do not advertise a Redis-backed store before adapter verification.
7. **PASS** — Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

Mã/tài liệu đối chiếu:

- [/Users/gengyang/Desktop/Repo/intervir/session/session.vri:127](/Users/gengyang/Desktop/Repo/intervir/session/session.vri:127)
- [/Users/gengyang/Desktop/Repo/intervir/middleware/csrf.vri:78](/Users/gengyang/Desktop/Repo/intervir/middleware/csrf.vri:78)
- [/Users/gengyang/Desktop/Repo/intervir/core/crypto.vri](/Users/gengyang/Desktop/Repo/intervir/core/crypto.vri)

Evidence: probe-session_capacity-O*.run.log; iv-test_session-O*.run.log; iv-test_http_cookie-O*.run.log; iv-test_middleware_csrf-O*.run.log

## IVIR-ISS-0004 — NEEDS_WORK

A real 200002-byte JSON response is captured as 130818 bytes, with native string length read as 272. TestClient reads once into a fixed 131072-byte buffer, and url_copy_substr returns raw C-string allocations cast to Vir strings without a length header.

Việc cần làm:

- Capture responses with growable or explicitly configured bounded storage and observable overflow/errors; preserve bytes including embedded NUL.
- Return ABI-correct owned native strings from response body/header helpers; define response/client teardown.
- Replace the global non-atomic temporary-path counter and predictable non-exclusive file opening with an isolated safe capture resource.
- Add streaming/cancellation, JSON/form/multipart/session/error middleware, independent setup/teardown, and controlled clock/store tests.

Đối chiếu tiêu chí:

1. **PASS** — Publish an app-level injection/test-client API with request builders and response inspection, using actual app dispatch semantics.
2. **PARTIAL** — Cover JSON, form, multipart, cookies, sessions, headers and error middleware; provide a cookie-jar facility.
3. **FAIL** — Provide isolated app setup/teardown and controllable clock/store dependencies without a global mutable test singleton.
4. **FAIL** — Test streaming bodies, cancellation, multiple requests and resource cleanup.
5. **PARTIAL** — Keep socket-level protocol integration tests alongside injection tests; document what injection does not exercise.
6. **PASS** — Add consumer examples that run deterministically without ports or live external services.
7. **PASS** — Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

Mã/tài liệu đối chiếu:

- [/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:266](/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:266)
- [/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:504](/Users/gengyang/Desktop/Repo/intervir/http/test_client.vri:504)
- [stdlib/vir/net/url.vri:60](/Users/gengyang/Vir-3.0/stdlib/vir/net/url.vri:60)

Evidence: probe-test_client_large-O*.run.log; iv-test_app_test_client-O*.run.log

## IVIR-ISS-0005 — NEEDS_WORK

The roadmap has useful states/contracts, but OpenAPI, durable jobs, email delivery and cloud drivers still have only future milestones rather than focused open implementation/deferral owners or user-reviewed exclusions. Two cited follow-ups (STLB-ISS-0050/0055) are already CLOSED and do not cover all outstanding adapter work.

Việc cần làm:

- Inventory executable tests per extension; semantic --check is not transport/delivery verification.
- Create reciprocal open follow-up ISSUEs for each unfinished domain with explicit contracts and acceptance gates, or record an actual user-reviewed exclusion.
- Keep protocol helpers separate from verified providers, persistence, authentication/TLS, retry and shutdown integration.

Đối chiếu tiêu chí:

1. **PARTIAL** — Inventory code, exports, docs and executed tests per extension; distinguish absent, partial, unverified and usable states.
2. **PASS** — Define OpenAPI generation/validation ownership in relation to canonical request schemas.
3. **PARTIAL** — Specify cache/session store TTL, serialization, namespacing, invalidation and store-failure contracts.
4. **PASS** — Specify durable-job persistence, retries, acknowledgement, idempotency and shutdown behavior before calling it a queue.
5. **PASS** — Separate mail protocol/MIME primitives from provider delivery/authentication/TLS and retry integration.
6. **PARTIAL** — Define an upload/object-store adapter boundary and failure cleanup; create focused linked issues where implementation is justified.
7. **FAIL** — Keep this roadmap open until every scoped extension has an explicit implementation, tracked deferral or user-reviewed exclusion.
8. **PASS** — Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

Mã/tài liệu đối chiếu:

- [papers/IVIR/reports/IVIR-RPT-0005_intervir_web_ecosystem_extensions_evidence_based_adapter_roadmap_report.md:124](/Users/gengyang/Vir-3.0/papers/IVIR/reports/IVIR-RPT-0005_intervir_web_ecosystem_extensions_evidence_based_adapter_roadmap_report.md:124)

Evidence: papers/IVIR/reports/IVIR-RPT-0005_intervir_web_ecosystem_extensions_evidence_based_adapter_roadmap_report.md

## STLB-ISS-0001 — NEEDS_WORK

tensor_arena_alloc accepts -64 and moves its cursor to -64; indexing/shape arithmetic lacks complete bounds/overflow checks and views carry raw data pointers without owner lifetime representation.

Việc cần làm:

- Reject negative sizes/ranks/dimensions and checked-overflow failures before changing allocator state or calculating addresses.
- Use mutation-capable borrow modes for tensor_set/tensor_set_flat instead of mutating raw storage through &Tensor.
- Define owner/view/arena/external-storage lifetimes and test access after owner free/reset, escaping views, dynamic indices, constructor failure and allocation failure.
- Review placeholder numerical helpers: exp(x<0) returns 0, log is a halving count, tanh/sigmoid are sign steps, and _fma_f64 is ordinary mul+add. Do not advertise these as production-correct implementations.

Đối chiếu tiêu chí:

1. **PARTIAL** — Every public export is inventoried with signature, ownership, lifetime, error behavior, and at least one intended caller.
2. **PASS** — `math.tensor` passes `--check` with zero errors using a newly built active compiler; fixes do not suppress legitimate move or type diagnostics.
3. **FAIL** — Focused executable tests cover construction, indexing, views, reductions, dense matmul, external storage bounds/lifetime, and failure paths.
4. **PASS** — Module identity and exports resolve through `stdlib/stdlib.vri` from a consumer outside the module's source directory.
5. **FAIL** — Ownership tests include moved values, shared/mutable borrows, escaping views, and invalid use after owner/storage lifetime ends.
6. **PARTIAL** — Existing Q8_0 and compiler-native tensor contracts remain green.
7. **PARTIAL** — Supported targets and optimization levels are tested or explicitly reported as unsupported; compilation alone is not closure evidence.
8. **PASS** — A VPS PLAN and REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/math/tensor.vri:119](/Users/gengyang/Vir-3.0/stdlib/vir/math/tensor.vri:119)
- [stdlib/vir/math/tensor.vri:239](/Users/gengyang/Vir-3.0/stdlib/vir/math/tensor.vri:239)
- [stdlib/vir/math/tensor.vri:394](/Users/gengyang/Vir-3.0/stdlib/vir/math/tensor.vri:394)
- [stdlib/vir/math/tensor.vri:414](/Users/gengyang/Vir-3.0/stdlib/vir/math/tensor.vri:414)
- [stdlib/vir/math/tensor.vri:1638](/Users/gengyang/Vir-3.0/stdlib/vir/math/tensor.vri:1638)

Evidence: check-math-tensor.log; probe-tensor_negative-O*.run.log; memory-full-O*.log

## STLB-ISS-0002 — CLOSURE_SUPPORTED

VPS 2.1 interoperability is supported by inspected translation/escaping paths, the existing contract, group 28 (9/9), and 224 independent pattern/input comparisons per optimization level (896 pairs total; each checks fullMatch and isMatch). Unicode scalar support is explicitly outside this issue.

Việc cần làm:

- Keep the VPS 2.1 boundary explicit; never reuse this CLOSED issue as owner for unfinished VPS 2.2 Unicode engine work.

Đối chiếu tiêu chí:

1. **PASS** — Specify the target regex dialect, byte/Unicode model, escaping rules, anchor behavior, and capture policy for `virgex.toRegex`.
2. **PASS** — Expose `virgex.toRegex` through the public namespace with the documented `Result`-based failure contract; the minimal reproduction compiles.
3. **PASS** — Translate every construct in active VPS 2.1: literals, standard and negated atoms, digit-range atoms, all quantifier forms, prefix optional, groups and alternation, leading/trailing anchors, literal-space tokens, and single/block escapes.
4. **PASS** — Reject malformed or untranslatable VPS without identity echo, partial output, panic, or silent token loss.
5. **PASS** — Add differential tests that compile the emitted regex and compare full-match/search behavior with the source VPS over positive, negative, empty, escaped-symbol, and extraction-sensitive fixtures.
6. **PASS** — Update `stdlib/registry/virgex.md` to describe the implemented behavior and remove stale stub claims.
7. **PASS** — Run the focused Virgex/Regex equivalence and parser suites, then `./paper registry --check` and `./paper validate`.

Mã/tài liệu đối chiếu:

- [stdlib/vir/virgex/virgex.vri:659](/Users/gengyang/Vir-3.0/stdlib/vir/virgex/virgex.vri:659)
- [stdlib/vir/virgex/virgex.vri:759](/Users/gengyang/Vir-3.0/stdlib/vir/virgex/virgex.vri:759)
- [stdlib/registry/virgex.md](/Users/gengyang/Vir-3.0/stdlib/registry/virgex.md)

Evidence: toregex-differential-O*.run.log; group28.log; ../contracts-O*.log

## STLB-ISS-0011 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Bound PostgreSQL frame/row parsing; see pg_truncated.vri.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0024.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/net/postgres.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/net/postgres.vri](/Users/gengyang/Vir-3.0/stdlib/vir/net/postgres.vri)

Evidence: check-net-postgres.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0012 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Propagate SQLITE_BUSY and maintain database/statement ownership; see sqlite_busy_close.vri.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0025.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/db/sqlite.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/db/sqlite.vri](/Users/gengyang/Vir-3.0/stdlib/vir/db/sqlite.vri)

Evidence: check-db-sqlite.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0013 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Reuse removed slots, define zero capacity, and bound retained entries; see lru_edges.vri.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0026.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/collections/lru.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/collections/lru.vri](/Users/gengyang/Vir-3.0/stdlib/vir/collections/lru.vri)

Evidence: check-collections-lru.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0014 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Audit lifetime of string pointers stored as integers in _def_new/_res_new; add dynamic-string/arena and repeated-parse tests.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/cli/args.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/cli/args.vri](/Users/gengyang/Vir-3.0/stdlib/vir/cli/args.vri)

Evidence: check-cli-args.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0015 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Define ownership of request/route/parameter strings and maps; cover failed matches and disposal.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0027.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/web/router.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/web/router.vri](/Users/gengyang/Vir-3.0/stdlib/vir/web/router.vri)

Evidence: check-web-router.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0016 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Escape JSON message/key/value data and define mutex/span/map cleanup; see log_json.vri.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0028.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/log/structured.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/log/structured.vri](/Users/gengyang/Vir-3.0/stdlib/vir/log/structured.vri)

Evidence: check-log-structured.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0017 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Reject negative counter increments and substantiate thread-safety; see metrics_negative.vri.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0029.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/observability/metrics.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/observability/metrics.vri](/Users/gengyang/Vir-3.0/stdlib/vir/observability/metrics.vri)

Evidence: check-observability-metrics.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0018 — FIX_CONFIRMED_GATE_BLOCKED

The original syntax/import/build blocker is repaired: direct semantic check and external consumer pass. This is not a full API or memory-safety acceptance. The rebuilt native architecture gate crashes with exit 139.

Việc cần làm:

- Fix the native vir-pass-check failure without disabling metadata/dependency checks, then rerun the required module/regression gates.
- Implement verified typed FFI ABI marshalling or reject unsupported signatures; see ffi_float.vri.
- Apply the clean-code rules to the touched repair paths; retain unrelated user changes and keep implementation/API issue scopes distinct. Track the independent public contract work under STLB-ISS-0030.

Đối chiếu tiêu chí:

1. **PASS** — The registered module passes `./bin/virc stdlib/vir/ffi/ffi.vri --check --json` with zero diagnostics on a newly built active compiler.
2. **PASS** — Public exports resolve from a consumer outside the module source directory through `stdlib/stdlib.vri`.
3. **PARTIAL** — A focused regression test fails before the repair and passes afterward, including the relevant error or ownership path.
4. **PARTIAL** — The repair uses current Vir syntax and explicitly exported dependency names; it does not rely on selective-import fail-open behavior.
5. **BLOCKED** — Existing module/resolver and relevant stdlib test groups remain green.
6. **PARTIAL** — Any API contract change is linked to the applicable API specification issue rather than being decided implicitly in this implementation issue.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/vir/ffi/ffi.vri](/Users/gengyang/Vir-3.0/stdlib/vir/ffi/ffi.vri)

Evidence: check-ffi-ffi.log; ../contracts-O0.log through ../contracts-O3.log; module-resolver.log; pass-check.log

## STLB-ISS-0019 — NEEDS_WORK

State concrete parse error types, tree ownership/borrow lifetimes, child mutation ownership, cleanup, and concurrency. Reconcile the documented ParseError result with the source error representation.

Việc cần làm:

- State concrete parse error types, tree ownership/borrow lifetimes, child mutation ownership, cleanup, and concurrency. Reconcile the documented ParseError result with the source error representation.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `xml / data.xml` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **PARTIAL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/xml.md](/Users/gengyang/Vir-3.0/stdlib/registry/xml.md)
- [stdlib/vir/data/xml.vri](/Users/gengyang/Vir-3.0/stdlib/vir/data/xml.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0020 — NEEDS_WORK

Published stable sort.isSorted is not exported; documented_sort.vri fails E2113. Publish executable names or implement the approved facade, then test move-bearing element types and comparator ownership.

Việc cần làm:

- Published stable sort.isSorted is not exported; documented_sort.vri fails E2113. Publish executable names or implement the approved facade, then test move-bearing element types and comparator ownership.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `sort` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **FAIL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/sort.md](/Users/gengyang/Vir-3.0/stdlib/registry/sort.md)
- [stdlib/vir/sort/sort.vri](/Users/gengyang/Vir-3.0/stdlib/vir/sort/sort.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0021 — NEEDS_WORK

Deferred classification is explicit. Complete the pointer-invalidation, growth, alignment, and reset/free lifetime contract; relocating/freeing the backing allocation invalidates previously returned pointers. A lexical-arena test alone is not low-level API verification.

Việc cần làm:

- Deferred classification is explicit. Complete the pointer-invalidation, growth, alignment, and reset/free lifetime contract; relocating/freeing the backing allocation invalidates previously returned pointers. A lexical-arena test alone is not low-level API verification.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `mem.arena` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **PARTIAL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/arena.md](/Users/gengyang/Vir-3.0/stdlib/registry/arena.md)
- [stdlib/vir/mem/arena.vri](/Users/gengyang/Vir-3.0/stdlib/vir/mem/arena.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0022 — NEEDS_WORK

Published stable test.expectTrue is not exported; documented_test.vri fails E2113. Align the public table with actual exports; document callback lifetime, reporting/error behavior, and cleanup.

Việc cần làm:

- Published stable test.expectTrue is not exported; documented_test.vri fails E2113. Align the public table with actual exports; document callback lifetime, reporting/error behavior, and cleanup.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `test` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **FAIL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/test.md](/Users/gengyang/Vir-3.0/stdlib/registry/test.md)
- [stdlib/vir/test/test.vri](/Users/gengyang/Vir-3.0/stdlib/vir/test/test.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0023 — NEEDS_WORK

Define stored-string ownership, store disposal and concurrency. _split_lines scans to NUL instead of using the native string length; add embedded-NUL diff coverage and clarify the text/binary contract.

Việc cần làm:

- Define stored-string ownership, store disposal and concurrency. _split_lines scans to NUL instead of using the native string length; add embedded-NUL diff coverage and clarify the text/binary contract.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `test.snapshot` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **PARTIAL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/snapshot.md](/Users/gengyang/Vir-3.0/stdlib/registry/snapshot.md)
- [stdlib/vir/test/snapshot.vri](/Users/gengyang/Vir-3.0/stdlib/vir/test/snapshot.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0024 — NEEDS_WORK

pg_parse_message accepts a 5-byte frame claiming a 100-byte message and copies 96 guard bytes. Validate all frame/row lengths, offsets and terminators before reads/copies; return explicit truncation errors.

Việc cần làm:

- pg_parse_message accepts a 5-byte frame claiming a 100-byte message and copies 96 guard bytes. Validate all frame/row lengths, offsets and terminators before reads/copies; return explicit truncation errors.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `net.postgres` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/postgres.md](/Users/gengyang/Vir-3.0/stdlib/registry/postgres.md)
- [stdlib/vir/net/postgres.vri](/Users/gengyang/Vir-3.0/stdlib/vir/net/postgres.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0025 — NEEDS_WORK

Busy-close is silently ignored and db.open becomes false while the handle remains live. Separate pure-Vir and FFI contracts, propagate close/step/bind failures, invalidate finalized handles, and verify pending statements/repeated cleanup.

Việc cần làm:

- Busy-close is silently ignored and db.open becomes false while the handle remains live. Separate pure-Vir and FFI contracts, propagate close/step/bind failures, invalidate finalized handles, and verify pending statements/repeated cleanup.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `db.sqlite` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/sqlite.md](/Users/gengyang/Vir-3.0/stdlib/registry/sqlite.md)
- [stdlib/vir/db/sqlite.vri](/Users/gengyang/Vir-3.0/stdlib/vir/db/sqlite.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0026 — NEEDS_WORK

Zero-capacity caches store one entry, and a capacity-2 empty cache retains 1000 slots after 1000 put/remove pairs. The stable generic lru.alloc facade is also absent (E2113). Define key/value ownership and reuse/dispose entries.

Việc cần làm:

- Zero-capacity caches store one entry, and a capacity-2 empty cache retains 1000 slots after 1000 put/remove pairs. The stable generic lru.alloc facade is also absent (E2113). Define key/value ownership and reuse/dispose entries.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `collections.lru` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **FAIL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/lru.md](/Users/gengyang/Vir-3.0/stdlib/registry/lru.md)
- [stdlib/vir/collections/lru.vri](/Users/gengyang/Vir-3.0/stdlib/vir/collections/lru.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0027 — NEEDS_WORK

Specify actual exported names, raw-pointer/map string ownership, mount/match lifetime, failure handling, cleanup and concurrency; add negative external-consumer tests for the documented contract.

Việc cần làm:

- Specify actual exported names, raw-pointer/map string ownership, mount/match lifetime, failure handling, cleanup and concurrency; add negative external-consumer tests for the documented contract.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `web.router` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **PARTIAL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/router.md](/Users/gengyang/Vir-3.0/stdlib/registry/router.md)
- [stdlib/vir/web/router.vri](/Users/gengyang/Vir-3.0/stdlib/vir/web/router.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0028 — NEEDS_WORK

Quotes/newlines in messages produce invalid JSON; keys and values are concatenated without escaping too. Align stable names and actual exports, define record/span lifetime and mutex cleanup, and test concurrent emit/level updates.

Việc cần làm:

- Quotes/newlines in messages produce invalid JSON; keys and values are concatenated without escaping too. Align stable names and actual exports, define record/span lifetime and mutex cleanup, and test concurrent emit/level updates.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `log.structured` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/log.md](/Users/gengyang/Vir-3.0/stdlib/registry/log.md)
- [stdlib/vir/log/structured.vri](/Users/gengyang/Vir-3.0/stdlib/vir/log/structured.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0029 — NEEDS_WORK

A monotonic counter accepts -5 and becomes negative. The document claims thread-safe primitives but source map read/modify/write has no synchronization. Specify ownership/label escaping, histogram limits, cleanup and supported concurrent semantics.

Việc cần làm:

- A monotonic counter accepts -5 and becomes negative. The document claims thread-safe primitives but source map read/modify/write has no synchronization. Specify ownership/label escaping, histogram limits, cleanup and supported concurrent semantics.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `observability.metrics` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/metrics.md](/Users/gengyang/Vir-3.0/stdlib/registry/metrics.md)
- [stdlib/vir/observability/metrics.vri](/Users/gengyang/Vir-3.0/stdlib/vir/observability/metrics.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0030 — NEEDS_WORK

Calling native fabs with a declared F64 signature returns Success containing CType.I64. _cval_arg uses integer payloads, and ffi_call ignores argument dtype metadata. Implement an ABI capability matrix or reject unsupported signatures before dispatch; define DynLib/symbol/string lifetimes.

Việc cần làm:

- Calling native fabs with a declared F64 signature returns Success containing CType.I64. _cval_arg uses integer payloads, and ffi_call ignores argument dtype metadata. Implement an ABI capability matrix or reject unsupported signatures before dispatch; define DynLib/symbol/string lifetimes.
- Separate approved stable APIs from proposed migration targets. Compile examples directly from the actual public interface.
- Complete the explicit ownership/borrow/error/cleanup/concurrency/platform sections required by AC3; attach negative tests rather than citing naming validation alone.

Đối chiếu tiêu chí:

1. **PASS** — Decide and record whether `ffi` is public stable, public experimental, deferred, or internal.
2. **PASS** — If public, add a schema-conforming API document at the reviewed canonical namespace path and include a migration map from current module/source names.
3. **PARTIAL** — Define exported types and functions, parameter/return contracts, ownership and lifetime behavior, error model, resource cleanup, concurrency, determinism, and platform constraints where applicable.
4. **PARTIAL** — Align `stdlib/stdlib.vri`, source exports, registry documentation, and `STLB-SPC-0001`; remove or label misleading public aliases.
5. **FAIL** — Add at least one external consumer contract test plus negative tests for documented failures or invalid use.
6. **PASS** — Keep implementation buildability work independently traceable and do not mark this issue complete merely because the source compiles.
7. **PASS** — A VPS PLAN and verification REPORT link this ISSUE before closure.

Mã/tài liệu đối chiếu:

- [stdlib/registry/ffi.md](/Users/gengyang/Vir-3.0/stdlib/registry/ffi.md)
- [stdlib/vir/ffi/ffi.vri](/Users/gengyang/Vir-3.0/stdlib/vir/ffi/ffi.vri)

Evidence: documented_*.check.log; ../contracts-O0.log through ../contracts-O3.log; probe-*.run.log / probe-log_json-O*.validate.log

## STLB-ISS-0033 — CLOSURE_SUPPORTED

The naming decision is reconciled: safe lookup uses vec_try/vec_try_get, swapRemove is an actual entity method, legacy symbols remain, and canonical/compatibility external consumers pass at O0–O3. No compiler resolution change is required for this naming-only issue.

Việc cần làm:

- Keep the reserved try explanation and the naming-only scope. Do not claim that this decision certifies every Vec allocator or generic lifetime path.

Đối chiếu tiêu chí:

1. **PASS** — Chọn one-level UFCS thay cho scoped method groups.
2. **PASS** — Loại bỏ `self.get.try`; cung cấp tra cứu an toàn qua `vec_try` / `vec_try_get` phù hợp với quy tắc từ khoá bảo lưu `try`.
3. **PASS** — Đổi `self.swap.remove` thành method riêng `self.swapRemove(i)`.
4. **PASS** — Giữ compatibility identities/symbols cho migration.
5. **PASS** — Không thay đổi ordinary field, callable-field, method, hoặc free-UFCS resolution.
6. **PASS** — External Vec consumer compile qua canonical spelling sau khi các compiler generic-UFCS gaps liên quan được giải quyết; tiêu chí này thuộc `STLB-ISS-0032` và không reopen quyết định naming ba cấp.

Mã/tài liệu đối chiếu:

- [stdlib/vir/collections/vec.vri:107](/Users/gengyang/Vir-3.0/stdlib/vir/collections/vec.vri:107)
- [stdlib/vir/collections/vec.vri:761](/Users/gengyang/Vir-3.0/stdlib/vir/collections/vec.vri:761)
- [papers/STLB/reports/STLB-RPT-0003_flat_vec_ufcs_naming_closure_verification_report.md](/Users/gengyang/Vir-3.0/papers/STLB/reports/STLB-RPT-0003_flat_vec_ufcs_naming_closure_verification_report.md)

Evidence: extra-positive-O*.log; module-resolver.log

## STLB-ISS-0037 — NEEDS_WORK

The five-run paired benchmark passes its measured speed requirement, but the current contract uses a single fixed workload and a 50ms wall-clock threshold; it does not implement native deterministic haystack-size and NFA-size scaling gates or preserve a reproducible allocation/tag-copy profile.

Việc cần làm:

- Preserve the five-run raw measurements, exact checksums, warm-up exclusion, process rotation and toolchains.
- Add native deterministic operation/allocation counters and increasing haystack/NFA corpora with mutation controls.
- Profile fullmatch_hit/search_miss/find_all_dense with allocation, tag-copy and generated-code attribution; keep untested targets explicitly unverified.

Đối chiếu tiêu chí:

1. **PASS** — Preserve the four-language ASCII benchmark with pinned patterns, inputs, checksums, warm-up exclusion, process-order rotation, toolchain reporting, and median aggregation.
2. **PARTIAL** — Capture a reproducible profile for `fullmatch_hit`, `search_miss`, and `find_all_dense`, quantifying allocation, tag-copy, state-dispatch, string access, and generated-code costs before selecting an optimization.
3. **PASS** — Add a capture-free execution path or equivalent verified optimization that avoids fixed 32-slot tag-vector construction/copying when the compiled pattern has no captures.
4. **PARTIAL** — Remove avoidable per-candidate and per-byte heap allocation from the common search path, or provide profile evidence that remaining allocation is not a material cost.
5. **PASS** — On the same benchmark host and toolchain class, reduce every Virgex workload by at least 4x from this ISSUE's recorded baseline and eliminate every row above 50x the corresponding Go median, using at least 5 runs.
6. **FAIL** — Add native deterministic scaling coverage for increasing haystack and NFA sizes, with fail-closed regression thresholds that do not depend on Python orchestration.
7. **PARTIAL** — Preserve exact checksum agreement and pass the focused Virgex parser, Pattern engine, Virgex/Regex equivalence, ownership, and memory tests.
8. **PASS** — Record macOS ARM64 results and either execute Linux/x86-64 coverage or mark those targets explicitly unverified in the implementation REPORT.
9. **PASS** — Create an approved PLAN and an accepted REPORT mapping evidence to every criterion before resolution or closure.

Mã/tài liệu đối chiếu:

- [tests/spec_gap_contract/test_stdlib_virgex_contract.vri:95](/Users/gengyang/Vir-3.0/tests/spec_gap_contract/test_stdlib_virgex_contract.vri:95)
- [stdlib/vir/pattern/engine.vri:628](/Users/gengyang/Vir-3.0/stdlib/vir/pattern/engine.vri:628)
- [benchmarks/virgex-regex/run.sh](/Users/gengyang/Vir-3.0/benchmarks/virgex-regex/run.sh)

Evidence: virgex-benchmark-5runs.log; group28.log; ../contracts-O*.log

## STLB-ISS-0045 — NEEDS_WORK

The module has primitive field checks, path builders and query/form parsing. The fixture builds nested paths manually and labels integration as simulation; it does not validate nested schemas or bind JSON/query/form through real InterVir routing.

Việc cần làm:

- Implement or explicitly narrow the approved nested schema/default/unknown-field contract with tracked follow-up ownership.
- Add real InterVir JSON/query/form request-binding tests, nested object/array failures, Unicode, malformed coercions and observable error budgets.
- Use explicit native string lengths; _str_byte_count and length validation currently stop at NUL.

Đối chiếu tiêu chí:

1. **PARTIAL** — Publish canonical public API, export list, ownership, coercion and unknown-field policies; distinguish proposed names from existing exports.
2. **FAIL** — Validate nested object/array data, optional/default fields and primitive constraints with deterministic field-path errors.
3. **FAIL** — Bind JSON/query/form inputs in InterVir without placing HTTP dependencies in stdlib.
4. **PASS** — Use growable errors or an explicit configurable error budget with an observable limit result; test more than 16 errors.
5. **PARTIAL** — Test malformed input, ambiguous coercion, nested failures, Unicode and independent imports; document migration from existing helpers.
6. **PASS** — Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

Mã/tài liệu đối chiếu:

- [stdlib/vir/data/validator.vri:47](/Users/gengyang/Vir-3.0/stdlib/vir/data/validator.vri:47)
- [stdlib/vir/data/validator.vri:261](/Users/gengyang/Vir-3.0/stdlib/vir/data/validator.vri:261)
- [tests/spec_gap_contract/test_stdlib_validator_contract.vri:44](/Users/gengyang/Vir-3.0/tests/spec_gap_contract/test_stdlib_validator_contract.vri:44)

Evidence: ../contracts-O*.log

## STLB-ISS-0047 — NEEDS_WORK

Independent multipart parsers in one process use the same spill filename and the second upload overwrites the first. The path uses only PID mod 10 and partSequence mod 10, opens with truncation, and has no exclusive creation.

Việc cần làm:

- Create collision-resistant/exclusively opened private spill files; retain full identity and test concurrent parsers plus >10 file parts.
- Handle fd 0 as valid: sink writing/cancel/cleanup currently use >0 tests.
- Release in-progress memory sinks on cancellation/error, define successful-part ownership transfer, and prove idempotent cleanup.
- Add real upload-to-file adapter, slow-consumer cancellation, injected disk/short-write failures, and bounded peak-memory evidence.

Đối chiếu tiêu chí:

1. **PARTIAL** — Define byte-stream read/write, EOF/error, partial progress, backpressure, cancellation and resource-ownership contracts.
2. **PARTIAL** — Parse boundaries and part headers across arbitrary chunk splits, including binary/NUL data and malformed/truncated inputs.
3. **PASS** — Separate configurable request/part/header/count budgets from internal capacities; never silently truncate valid input.
4. **FAIL** — Integrate InterVir upload-to-file sinks and an adapter boundary for object storage; remove temporary data on error/disconnect.
5. **FAIL** — Test more than 16 parts, data above old buffers, slow consumers, cancellation, disk errors and bounded peak memory.
6. **PASS** — Register and document actual module identities after design; preserve existing buffered callers through explicit adapters.
7. **PASS** — Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

Mã/tài liệu đối chiếu:

- [stdlib/vir/net/multipart.vri:303](/Users/gengyang/Vir-3.0/stdlib/vir/net/multipart.vri:303)
- [stdlib/vir/net/multipart.vri:529](/Users/gengyang/Vir-3.0/stdlib/vir/net/multipart.vri:529)
- [stdlib/vir/net/multipart.vri:674](/Users/gengyang/Vir-3.0/stdlib/vir/net/multipart.vri:674)
- [stdlib/vir/net/multipart.vri:706](/Users/gengyang/Vir-3.0/stdlib/vir/net/multipart.vri:706)

Evidence: probe-multipart_collision-O*.run.log

## STLB-ISS-0048 — NEEDS_WORK

tcp_read_all_string reports read(-1) as a successful empty EOF; any negative read after partial data is also hidden by the same branch. Existing real TCP/UDP loopback tests pass outside sandbox but do not establish the complete lifecycle/target contract.

Việc cần làm:

- Separate error, EOF and would-block/interrupted behavior; preserve partial progress with explicit failure information.
- Validate array capacities/length arguments, bound read-all growth explicitly and check overflow/allocation failures.
- Test binary/NUL and >64KiB payloads, partial I/O, refused connections, invalid/reused handles, deadlines/cancellation, IPv6 and target-specific supported/unsupported behavior.

Đối chiếu tiêu chí:

1. **PARTIAL** — Review and publish one canonical entry point; socket is a requested namespace candidate, not an existing verified module. Define net compatibility and migration explicitly.
2. **PASS** — Implement and test TCP connect/listen/accept/read/write/shutdown/close and actual UDP bind/send/receive with peer addresses.
3. **PARTIAL** — Define IPv4/IPv6/DNS and optional local-socket support profiles with validated ports and target-specific address layouts.
4. **FAIL** — Preserve NUL and binary payloads, handle partial reads/writes, EOF, interrupted syscalls, would-block and zero-progress behavior.
5. **PARTIAL** — Expose timeout/deadline, nonblocking/readiness/cancellation integration and socket options with honest supported-target errors.
6. **PARTIAL** — Use growable or explicitly bounded read-all behavior; test payloads above 64 KiB and ensure no silent clipping.
7. **PARTIAL** — Verify cleanup on failure and repeated close/invalid-handle policy; test loopback TCP/UDP plus refused connections and option failures per supported target.
8. **PARTIAL** — Keep HTTP/WebSocket and application routing in higher layers; migrate InterVir reusable transport utilities through explicit adapters.
9. **PASS** — Link a PLAN and an accepted verification REPORT evaluating every criterion before closure; document unsupported targets and remaining work.

Mã/tài liệu đối chiếu:

- [stdlib/vir/net/net.vri:572](/Users/gengyang/Vir-3.0/stdlib/vir/net/net.vri:572)
- [stdlib/vir/net/net.vri:632](/Users/gengyang/Vir-3.0/stdlib/vir/net/net.vri:632)
- [stdlib/vir/net/net.vri:725](/Users/gengyang/Vir-3.0/stdlib/vir/net/net.vri:725)

Evidence: probe-socket_read_error-O*.run.log; ../socket-native-O*.log

## STLB-ISS-0051 — NEEDS_WORK

The eight direct native-header checks print success and exit 0, but the checked-in EXPECT oracle fails at every optimization level because print calls add extra newlines. A failing canonical contract cannot be described as a clean acceptance pass.

Việc cần làm:

- Fix fixture output/EXPECT alignment without removing assertions; rerun the exact native manifest.
- Document owned clones versus transferred/borrowed fallback results and test a dynamically allocated fallback across a lexical arena boundary.
- Retain Unicode/content/free/repeated-get checks and explicit target limitations.

Đối chiếu tiêu chí:

1. **PARTIAL** — Inventory public env string producers and classify owned, borrowed and fallback results.
2. **PASS** — Convert public results to the active native string ABI and document release behavior.
3. **FAIL** — Replace the failure reproduction with positive length/content/free tests at O0–O3.
4. **PARTIAL** — Exercise Unicode, missing keys, fallback lifetimes, repeated get/free and supported targets.
5. **PASS** — Link a PLAN and accepted REPORT before closure; do not treat the SQL test workaround as resolution.

Mã/tài liệu đối chiếu:

- [tests/strict_v2/env_get_native_header_repro.vri:34](/Users/gengyang/Vir-3.0/tests/strict_v2/env_get_native_header_repro.vri:34)
- [stdlib/vir/env.vri:555](/Users/gengyang/Vir-3.0/stdlib/vir/env.vri:555)
- [stdlib/vir/env.vri:728](/Users/gengyang/Vir-3.0/stdlib/vir/env.vri:728)

Evidence: extra-positive-O*.log; env-header.run.log

## STLB-ISS-0052 — NEEDS_WORK

Fresh exclusive-create, truncate and seek-overwrite probes pass O0–O3, along with the existing append/translation contract. The full raw-flag caller inventory, actual SQLite journal header-publication regression and supported-target provenance are not yet independently complete.

Việc cần làm:

- Keep the fresh open_modes positive/negative cases as a real regression fixture.
- Audit every raw/portable open flag caller including external InterVir temporary files; do not mix native numeric flags with portable flags implicitly.
- Run the real journal publication/recovery path and map canonical runtime/bootstrap sources to the rebuilt compiler and supported targets.

Đối chiếu tiêu chí:

1. **PARTIAL** — Audit the portable/native flag contract and every raw-flag caller.
2. **PASS** — Separate ambiguous encodings while preserving documented compatibility.
3. **PASS** — Verify create-without-append, explicit append, exclusive creation and truncation.
4. **PARTIAL** — Verify seek/write overwrite and journal header publication at O0–O3.
5. **PARTIAL** — Check runtime/bootstrap provenance and applicable compiler version policy.
6. **PASS** — Link a PLAN and accepted REPORT with native and supported target evidence.

Mã/tài liệu đối chiếu:

- [stdlib/vir/rt/syscall.vri:335](/Users/gengyang/Vir-3.0/stdlib/vir/rt/syscall.vri:335)
- [tests/spec_gap_contract/test_stdlib_open_flags_contract.vri](/Users/gengyang/Vir-3.0/tests/spec_gap_contract/test_stdlib_open_flags_contract.vri)

Evidence: open-modes-O*.run.log; ../contracts-O*.log

## VIR-ISS-0011 — NEEDS_WORK

Exact kw_entry inventory finds 107 unique spellings; the classification table omits extern while the parity table covers all 107. The 108/108 report claim is not reproducible using that inventory. The specification also presents Wasm mul+add as fused FMA and labels and/or/not as logical core forms, conflicting with the governing operator/one-rounding contracts.

Việc cần làm:

- Reconcile the exact inventory definition/count and classify every spelling, including extern and compatibility operators.
- Preserve the established native tensor/AI boundary but remove unverified implementation-equivalence claims from acceptance evidence.
- Resolve normative conflicts through the authorized language governance process; do not silently change the language SPEC during implementation or relax FMA semantics to match a bug.

Đối chiếu tiêu chí:

1. **PASS** — Định nghĩa taxonomy normative cho core keyword, native primitive, contextual form, library policy, compatibility alias và retired spelling.
2. **PARTIAL** — Ghi rõ `tensor` là native first-class type; `**` và `><` là native operators với direct semantic/IR/backend contract.
3. **PARTIAL** — Ghi rõ `infer`, `train`, `quantize` là native constructs và không yêu cầu stdlib wrapper làm semantic owner.
4. **FAIL** — Phân loại toàn bộ keyword/spelling hiện hành bằng taxonomy đã duyệt.
5. **PARTIAL** — Mỗi alias giữ lại phải có compatibility rationale và lifecycle; alias không tăng expressive power mặc định là ứng viên loại bỏ.
6. **PASS** — Đặt governance gate: không mở VIRC issue triển khai/removal mới cho quyết định surface khi VIR issue/SPEC còn chưa giải quyết.
7. **PARTIAL** — English/Vietnamese SPEC parity và revision history được cập nhật qua một approved VIR PLAN/REPORT trước khi issue đóng.

Mã/tài liệu đối chiếu:

- [compiler/src/frontend/lexer/tokens.vri:301](/Users/gengyang/Vir-3.0/compiler/src/frontend/lexer/tokens.vri:301)
- [papers/VIR/specs/VIR-SPC-0025_canonical_language_surface_taxonomy_and_native_primitives_specification.md:124](/Users/gengyang/Vir-3.0/papers/VIR/specs/VIR-SPC-0025_canonical_language_surface_taxonomy_and_native_primitives_specification.md:124)

Evidence: keyword-inventory.json; ../README.md

## VIR-ISS-0013 — NEEDS_WORK

Four states versus five phases is now reconciled, but YYYY.1.0 is a release tag form, not a compiler semantic-major boundary. The migration demo claims a working bounded lock-free port and warnings W1042/W1050; sync.port currently fails E2115 and contains conflicting include/import plus incompatible ring API assumptions.

Việc cần làm:

- Align release/removal rules with compiler/VERSIONING.md rather than assigning SemVer major meaning to calendar release counters.
- Distinguish proposed migration examples from executed evidence; verify diagnostic IDs and LSP fixes before claiming them implemented.
- Compile the actual port provider and prove concurrency/ownership equivalence if it remains the example, or select an approved working example. Do not assert native port has already been removed.

Đối chiếu tiêu chí:

1. **PASS** — SPEC hóa taxonomy cho compatibility alias, deprecated và removed forms.
2. **PASS** — Định nghĩa required metadata: replacement, since-version, removal boundary khi được duyệt, diagnostic code và fix applicability.
3. **FAIL** — Định nghĩa rule liên kết SPEC semantic version với compiler release.
4. **PASS** — Định nghĩa gate: VIR issue/SPEC phải resolved/approved trước khi tạo VIRC implementation issue cho cùng surface decision.
5. **PASS** — Định nghĩa evidence tối thiểu cho source audit, migration, LSP/formatter, stdlib/tests và bootstrap trước removal.
6. **FAIL** — Chứng minh policy trên ít nhất một alias removal và một form chuyển sang library/tooling, không dùng tensor/AI native forms làm migration mẫu.

Mã/tài liệu đối chiếu:

- [papers/VIR/specs/VIR-SPC-0026_language_syntax_deprecation_and_migration_policy_specification.md:95](/Users/gengyang/Vir-3.0/papers/VIR/specs/VIR-SPC-0026_language_syntax_deprecation_and_migration_policy_specification.md:95)
- [stdlib/vir/sync/port.vri:15](/Users/gengyang/Vir-3.0/stdlib/vir/sync/port.vri:15)
- [compiler/src/frontend/lexer/tokens.vri:396](/Users/gengyang/Vir-3.0/compiler/src/frontend/lexer/tokens.vri:396)

Evidence: port.check.log

## VIRC-ISS-0028 — NEEDS_WORK

Root partitioning, full 149x4 memory contracts and the 5-repeat projection scaling corpus pass. The loop corpus calls bump independently on each Cell and always records one round/six state operations; it does not exercise an increasing ownership dependency chain requiring fixed-point propagation.

Việc cần làm:

- Keep the passing root-partition/growth/mutator tests and full O0–O3 memory regression evidence.
- Add an increasing ownership dependency-chain corpus with asserted transfer dependencies and multi-round/finite-convergence coverage; do not use independent field increments as its substitute.
- Preserve fresh stage2/stage3 fixed-point evidence and the current version lineage. Native perf-scaling-test only covers the older named-borrow corpus; port the phase-2 projection/loop verifier to native without weakening its gates.

Đối chiếu tiêu chí:

1. **PASS** — Add dynamically resized root-owner indices for loan and moved-path overlap candidates, maintained by every mutator.
2. **PASS** — Preserve exact, ancestor/descendant, disjoint-field, constant-index, and dynamic-index alias semantics with positive and negative fixtures.
3. **PASS** — Add a projection-heavy increasing-size corpus with deterministic operation-count assertions and matched controls.
4. **PARTIAL** — Add loop fixed-point round/state counters and an increasing dependency chain corpus with a documented finite bound.
5. **PASS** — Pass the full memory contract at `-O0`, `-O1`, `-O2`, and `-O3` with deterministic diagnostics and IDE facts.
6. **PASS** — Synchronize generated compiler sources and verify self-host fixed point.
7. **PASS** — Link an approved PLAN and ACCEPTED REPORT before resolution.

Mã/tài liệu đối chiếu:

- [compiler/src/semantic/borrow/context.vri:589](/Users/gengyang/Vir-3.0/compiler/src/semantic/borrow/context.vri:589)
- [compiler/src/semantic/borrow/loans.vri](/Users/gengyang/Vir-3.0/compiler/src/semantic/borrow/loans.vri)
- [tests/perf_contract/test_borrow_checker_scaling.py:115](/Users/gengyang/Vir-3.0/tests/perf_contract/test_borrow_checker_scaling.py:115)

Evidence: memory-full-O*.log; pass8-projection-scaling.log; pass8-loop-scaling.log; fixedpoint-stage2.build.log; fixedpoint-stage3.build.log; fixedpoint.compare.log

