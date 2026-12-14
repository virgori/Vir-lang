#!/usr/bin/env node
// VIRON-ISS-0001 / VIRON-ISS-0002 / VIRON-ISS-0003:
// Black-box local lifecycle integration tests against a real native `viron` executable.
'use strict';

const assert = require('node:assert/strict');
const { execFileSync, spawnSync } = require('node:child_process');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');

const vironBin = path.resolve(process.argv[2] || './bin/viron');
const repoRoot = path.resolve(__dirname, '..', '..');
const vircBin = path.resolve(process.env.VIRC || path.join(repoRoot, 'bin', 'virc'));

assert.ok(fs.existsSync(vironBin), `viron binary missing: ${vironBin}`);
assert.ok(fs.existsSync(vircBin), `virc binary missing: ${vircBin}`);

const tmpRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'viron-lifecycle-'));
const virHome = path.join(tmpRoot, 'vir-home');
const baseEnv = {
    ...process.env,
    VIR_HOME: virHome,
    VIRC: vircBin,
    VIR_SYSROOT: repoRoot,
    PATH: `${path.dirname(vircBin)}:${process.env.PATH || ''}`,
};

function runViron(args, cwd = tmpRoot, extraEnv = {}) {
    return spawnSync(vironBin, args, {
        cwd,
        env: { ...baseEnv, ...extraEnv },
        encoding: 'utf8',
    });
}

function mustPass(args, cwd = tmpRoot, extraEnv = {}) {
    const res = runViron(args, cwd, extraEnv);
    assert.equal(
        res.status,
        0,
        `viron ${args.join(' ')} failed (exit=${res.status})\nstdout:\n${res.stdout}\nstderr:\n${res.stderr}`
    );
    return `${res.stdout}${res.stderr}`;
}

function mustFail(args, expectedCode, expectedPattern, cwd = tmpRoot, extraEnv = {}) {
    const res = runViron(args, cwd, extraEnv);
    const combined = `${res.stdout}${res.stderr}`;
    if (expectedCode !== null) {
        assert.equal(res.status, expectedCode, `expected exit ${expectedCode}, got ${res.status}\n${combined}`);
    } else {
        assert.notEqual(res.status, 0, `expected non-zero exit for viron ${args.join(' ')}\n${combined}`);
    }
    if (expectedPattern) {
        assert.match(combined, expectedPattern, `missing ${expectedPattern} in:\n${combined}`);
    }
    return combined;
}

try {
    // VIRON-LC-001: CLI baseline (--version, --help, unknown command exit 127)
    const verOut = mustPass(['--version']);
    assert.match(verOut, /viron 2\.1\.0/);
    const helpOut = mustPass(['--help']);
    assert.match(helpOut, /std <cmd>/);
    assert.match(helpOut, /toolchain <cmd>/);
    assert.match(helpOut, /package/);
    mustFail(['unknown_subcommand_xyz'], 127, /VIR4101/);
    console.log('PASS VIRON-LC-001 CLI baseline (--version, --help, unknown exit 127)');

    // VIRON-LC-002: Standalone app vertical slice (new, check, lock, build, release, run args, test, tree, resolve)
    const appDir = path.join(tmpRoot, 'apps', 'demo_app');
    fs.mkdirSync(appDir, { recursive: true });
    mustPass(['new', 'demo_app'], appDir);
    assert.ok(fs.existsSync(path.join(appDir, 'vir.toml')));
    assert.ok(fs.existsSync(path.join(appDir, 'module.list')));
    assert.ok(fs.existsSync(path.join(appDir, 'LICENSE')));
    assert.ok(fs.existsSync(path.join(appDir, 'src', 'main.vri')));
    assert.ok(fs.existsSync(path.join(appDir, 'tests', 'test_main.vri')));

    // Replace main.vri with one that checks forwarded argv cleanly
    fs.writeFileSync(
        path.join(appDir, 'src', 'main.vri'),
        'func main():\n    if arg_count() > 1 do\n        print_str(get_arg(1))\n    end\n    out 0\nend.\n'
    );
    mustPass(['check'], appDir);
    mustPass(['lock'], appDir);
    const lock1 = fs.readFileSync(path.join(appDir, 'vir.lock'), 'utf8');
    mustPass(['lock'], appDir);
    const lock2 = fs.readFileSync(path.join(appDir, 'vir.lock'), 'utf8');
    assert.equal(lock1, lock2, 'vir.lock must be byte-for-byte deterministic');
    mustPass(['lock', '--frozen'], appDir);

    mustPass(['build', '--frozen', '--offline'], appDir);
    assert.ok(fs.existsSync(path.join(appDir, 'target', 'debug', 'output')));
    mustPass(['build', '--release', '--frozen', '--offline'], appDir);
    assert.ok(fs.existsSync(path.join(appDir, 'target', 'release', 'output')));

    const runOut = mustPass(['run', 'ARG_ECHO_TOKEN_42'], appDir);
    assert.match(runOut, /ARG_ECHO_TOKEN_42/);
    const testOut = mustPass(['test'], appDir);
    assert.match(testOut, /PASS: tests\/test_basic\.vri/);
    mustPass(['tree'], appDir);
    mustPass(['resolve', 'demo_app'], appDir);
    console.log('PASS VIRON-LC-002 App vertical slice (new/check/lock/build/release/run-args/test/tree/resolve)');

    // VIRON-LC-003: Library workflow (new --lib, check, build, test, add, package .tar.zst) from alternate CWD
    const libDir = path.join(tmpRoot, 'alt-cwd-libs', 'demo_lib');
    fs.mkdirSync(libDir, { recursive: true });
    mustPass(['new', '--lib', 'demo_lib'], libDir);
    assert.ok(fs.existsSync(path.join(libDir, 'src', 'lib.vri')));
    mustPass(['check'], libDir);
    mustPass(['add', 'vir.collections', '^2.0.0'], libDir);
    assert.match(fs.readFileSync(path.join(libDir, 'vir.toml'), 'utf8'), /vir\.collections/);
    mustPass(['lock'], libDir);
    mustPass(['build', '--frozen', '--offline'], libDir);
    assert.ok(fs.existsSync(path.join(libDir, 'target', 'debug', 'lib.vri')));
    mustPass(['test'], libDir);

    // Packaging requires LICENSE -> remove scaffolded LICENSE to verify negative control first, then restore
    fs.unlinkSync(path.join(libDir, 'LICENSE'));
    mustFail(['package'], 1, /VIR4302/, libDir);
    fs.writeFileSync(path.join(libDir, 'LICENSE'), 'MIT License\n');
    const pkgOut = mustPass(['package'], libDir);
    assert.match(pkgOut, /\.tar\.zst/);
    const archivePath = path.join(libDir, 'target', 'package', 'demo_lib-0.1.0.tar.zst');
    assert.ok(fs.existsSync(archivePath) && fs.statSync(archivePath).size > 0);
    const tarList = execFileSync('sh', ['-c', 'zstd -dc "$1" | tar -tf -', '_', archivePath], { encoding: 'utf8' });
    assert.match(tarList, /vir\.toml/);
    assert.match(tarList, /module\.list/);
    assert.match(tarList, /LICENSE/);
    assert.match(tarList, /src\/lib\.vri/);
    console.log('PASS VIRON-LC-003 Library workflow (new --lib/add/lock/build/test/LICENSE-guard/package .tar.zst)');

    // VIRON-LC-004: Negative manifest / module.list / frozen lock diagnostics
    const badDir = path.join(tmpRoot, 'bad-project');
    fs.mkdirSync(badDir, { recursive: true });
    fs.writeFileSync(path.join(badDir, 'vir.toml'), 'name = "outside_pkg_section"\n');
    fs.writeFileSync(path.join(badDir, 'module.list'), 'root = src\n');
    mustFail(['check'], 1, /VIR4001/, badDir);

    fs.writeFileSync(path.join(badDir, 'vir.toml'), '[package]\nname = "bad_mod"\nversion = "0.1.0"\n');
    fs.writeFileSync(path.join(badDir, 'module.list'), 'rootjunk = src\n');
    mustFail(['check'], 1, /VIR4002/, badDir);

    fs.writeFileSync(path.join(badDir, 'module.list'), 'root = src\nbad_mod = main.vri\n');
    mustFail(['build', '--frozen'], 1, /VIR4204/, badDir);
    fs.writeFileSync(path.join(badDir, 'vir.lock'), 'name = "other_pkg"\nversion = "9.9.9"\n');
    mustFail(['build', '--frozen'], 1, /VIR4204/, badDir);
    console.log('PASS VIRON-LC-004 Negative manifest, module.list, and frozen-lock diagnostics (VIR4001/4002/4204)');

    // VIRON-LC-005: Global setup & cache lifecycle (path, info, clean arbitrary files, prune)
    mustPass(['setup']);
    const cachePathOut = mustPass(['cache', 'path']).trim();
    assert.equal(cachePathOut, path.join(virHome, 'cache'));
    mustPass(['cache', 'info']);
    const staleTmp = path.join(virHome, 'cache', 'tmp', 'arbitrary-leftover-123.part');
    fs.writeFileSync(staleTmp, 'partial');
    assert.ok(fs.existsSync(staleTmp));
    mustPass(['cache', 'clean']);
    assert.ok(!fs.existsSync(staleTmp), 'cache clean must delete arbitrary partial files');
    mustPass(['cache', 'prune']);
    console.log('PASS VIRON-LC-005 Setup and global cache lifecycle (path/info/clean/prune)');

    // VIRON-LC-006: Toolchain lifecycle (list, install, default, verify, repair, rollback + negative)
    mustPass(['toolchain', 'list']);
    mustFail(['toolchain', 'install', '9999.9.9'], 1, /VIR4101/);
    mustPass(['toolchain', 'install', '3.2.0'], repoRoot);
    assert.ok(fs.existsSync(path.join(virHome, 'toolchains', '3.2.0', 'bin', 'virc')));
    assert.ok(fs.existsSync(path.join(virHome, 'toolchains', '3.2.0', 'toolchain.json')));
    assert.ok(fs.existsSync(path.join(virHome, 'toolchains', '3.2.0', 'sysroot', 'stdlib', 'stdlib.vri')));
    mustPass(['toolchain', 'verify', '3.2.0']);
    mustPass(['toolchain', 'default', '2026.1']);
    assert.equal(fs.readFileSync(path.join(virHome, 'toolchains', 'active.txt'), 'utf8').trim(), '2026.1');
    mustPass(['toolchain', 'rollback']);
    mustPass(['toolchain', 'repair']);
    // Corrupt installed virc binary -> verify MUST reject
    fs.writeFileSync(path.join(virHome, 'toolchains', '3.2.0', 'bin', 'virc'), 'tiny');
    mustFail(['toolchain', 'verify', '3.2.0'], 1, /VIR4101/);
    console.log('PASS VIRON-LC-006 Toolchain lifecycle (install/verify/default/rollback/repair + corruption guard)');

    // VIRON-LC-007: Standard library lifecycle (list, verify-empty negative, install, update, verify, repair, rollback)
    mustPass(['std', 'list']);
    mustFail(['std', 'verify'], 1, /VIR4101/);
    mustPass(['std', 'install', 'vir.json'], repoRoot);
    assert.ok(fs.existsSync(path.join(virHome, 'sysroot', 'stdlib', 'stdlib.vri')));
    assert.ok(fs.existsSync(path.join(virHome, 'sysroot', 'stdlib', 'vir.json', 'module.json')));
    assert.ok(fs.existsSync(path.join(virHome, 'sysroot', 'stdlib', 'vir.json', 'lib.vri')));
    mustPass(['std', 'verify']);
    mustPass(['std', 'update']);
    mustPass(['std', 'update', 'vir.json']);
    mustPass(['std', 'rollback']);
    // Empty stdlib.vri -> verify MUST reject, then repair restores valid stdlib.vri
    fs.writeFileSync(path.join(virHome, 'sysroot', 'stdlib', 'stdlib.vri'), '');
    mustFail(['std', 'verify'], 1, /VIR4101/);
    mustPass(['std', 'repair']);
    mustPass(['std', 'verify']);
    console.log('PASS VIRON-LC-007 Stdlib lifecycle (list/install/update/verify/repair/rollback + corruption guard)');

    // VIRON-LC-008: Doctor health audit
    mustPass(['doctor']);
    mustPass(['doctor', '--repair']);
    console.log('PASS VIRON-LC-008 Doctor audit and --repair');

    // VIRON-LC-009: Stdlib isolation & canonical Viron project metadata
    assert.ok(!fs.existsSync(path.join(repoRoot, 'stdlib', 'vir', 'viron')), 'legacy stdlib/vir/viron must stay removed');
    const stdlibReg = fs.readFileSync(path.join(repoRoot, 'stdlib', 'stdlib.vri'), 'utf8');
    assert.doesNotMatch(stdlibReg, /^viron(\.| =)/m, 'stdlib/stdlib.vri must not contain legacy viron mappings');
    assert.ok(fs.existsSync(path.join(repoRoot, 'tools', 'viron', 'module.list')));
    assert.ok(fs.existsSync(path.join(repoRoot, 'tools', 'viron', 'vir.toml')));
    console.log('PASS VIRON-LC-009 Stdlib isolation & standalone Viron project metadata');

    console.log('Viron local lifecycle contract PASS (9/9)');
} finally {
    fs.rmSync(tmpRoot, { recursive: true, force: true });
}
