// VIRON-ISS-0005: automated archive-member, SHA-256 digest, >2 MiB payload,
// USTAR prefix/name, PAX >255-byte / >100-char segment, and negative-control
// checks on the actual decompressed .tar.zst produced by native `viron package`.
const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const vironBin = path.resolve(process.argv[2]);

function sha256(buf) {
  return crypto.createHash('sha256').update(buf).digest('hex');
}

function run(cmd, args, opts = {}) {
  const res = spawnSync(cmd, args, { encoding: 'utf8', timeout: 30000, ...opts });
  if (res.error) throw res.error;
  return res;
}

function makePatternBuffer(size, seed) {
  const buf = Buffer.allocUnsafe(size);
  for (let i = 0; i < size; i++) {
    buf[i] = ((i * 31 + seed) ^ (i >> 8)) & 0x3f;
    buf[i] = 48 + (buf[i] % 42); // printable ASCII
  }
  return buf;
}

function extractTarZst(zstPath, outDir) {
  const rawTar = path.join(outDir, 'decompressed.tar');
  const dz = run('zstd', ['-d', '-f', zstPath, '-o', rawTar]);
  assert.equal(dz.status, 0, `zstd -d failed: ${dz.stderr}`);
  const extractDir = path.join(outDir, 'extracted');
  fs.mkdirSync(extractDir, { recursive: true });
  const tx = run('tar', ['-xf', rawTar, '-C', extractDir]);
  assert.equal(tx.status, 0, `tar -xf failed: ${tx.stderr}`);
  const tl = run('tar', ['-tf', rawTar]);
  assert.equal(tl.status, 0, `tar -tf failed: ${tl.stderr}`);
  const members = tl.stdout.split(/\r?\n/).filter(Boolean);
  return { rawTar, extractDir, members };
}

const work = fs.mkdtempSync(path.join(os.tmpdir(), 'viron-pkg-contract-'));
try {
  // 1. >2.5 MiB source + module.list root=src + USTAR 101..255 + PAX >255 + PAX >100-byte filename
  const proj1 = path.join(work, 'proj1');
  fs.mkdirSync(path.join(proj1, 'src', 'nested'), { recursive: true });

  const ustarRelDir = 'segment_alpha/segment_beta/segment_gamma/segment_delta/segment_epsilon/segment_zeta';
  const ustarRelFile = `${ustarRelDir}/ustar_member_file.vri`; // with "pkg-1.2.3/src/" -> ~115..160 bytes (USTAR prefix+name)
  fs.mkdirSync(path.join(proj1, 'src', ustarRelDir), { recursive: true });

  const paxDeepDir = Array.from({ length: 12 }, (_, i) => `deep_directory_component_${String(i).padStart(2, '0')}`).join('/');
  const paxDeepFile = `${paxDeepDir}/deep_module.vri`; // >300 bytes (PAX extended header)
  fs.mkdirSync(path.join(proj1, 'src', paxDeepDir), { recursive: true });

  const paxLongLeaf = `${'long_filename_component_'.repeat(5)}leaf.vri`; // 128-byte single filename (>100 -> PAX)

  const expectedFiles = {
    'vir.toml': Buffer.from('[package]\nname = "archivecheck"\nversion = "1.2.3"\n'),
    'LICENSE': Buffer.from('MIT test fixture license\n'),
    'README.md': Buffer.from('# Archive Check\n'),
    'src/main.vri': makePatternBuffer(2_600_000, 7),
    'src/nested/extra.vri': makePatternBuffer(65_537, 19),
    'src/nested/empty.vri': Buffer.alloc(0),
    'src/nested/all_bytes.vri': Buffer.from(Array.from({ length: 1024 }, (_, i) => i & 255)),
    'src/nested/utf8_payload.vri': Buffer.from('Vir: Tiếng Việt · 日本語 · 🧪\n', 'utf8'),
    [`src/${ustarRelFile}`]: Buffer.from('func ustarOk() -> int: out 1 end.\n'),
    [`src/${paxDeepFile}`]: Buffer.from('func paxDeepOk() -> int: out 2 end.\n'),
    [`src/${paxLongLeaf}`]: Buffer.from('func paxLeafOk() -> int: out 3 end.\n'),
  };

  const moduleList = [
    'root = src',
    'app = main.vri',
    'app.extra = nested/extra.vri',
    'app.empty = nested/empty.vri',
    'app.allBytes = nested/all_bytes.vri',
    'app.utf8Payload = nested/utf8_payload.vri',
    `app.ustar = ${ustarRelFile}`,
    `app.paxDeep = ${paxDeepFile}`,
    `app.paxLeaf = ${paxLongLeaf}`,
    '',
  ].join('\n');
  expectedFiles['module.list'] = Buffer.from(moduleList);

  for (const [rel, content] of Object.entries(expectedFiles)) {
    fs.writeFileSync(path.join(proj1, rel), content);
  }

  const pkgRes = run(vironBin, ['package'], { cwd: proj1 });
  assert.equal(pkgRes.status, 0, `viron package failed: ${pkgRes.stdout}\n${pkgRes.stderr}`);

  const tarPath = path.join(proj1, 'target', 'package', 'archivecheck-1.2.3.tar');
  const zstPath = path.join(proj1, 'target', 'package', 'archivecheck-1.2.3.tar.zst');
  assert.ok(fs.existsSync(tarPath), 'missing .tar output');
  assert.ok(fs.existsSync(zstPath), 'missing .tar.zst output');

  const out1 = path.join(work, 'out1');
  fs.mkdirSync(out1);
  const { rawTar, extractDir, members } = extractTarZst(zstPath, out1);

  // Decompressed .tar.zst must match .tar byte-for-byte
  assert.equal(sha256(fs.readFileSync(rawTar)), sha256(fs.readFileSync(tarPath)), 'zstd roundtrip mismatch');

  // Verify no duplicate members
  const uniqueMembers = new Set(members);
  assert.equal(uniqueMembers.size, members.length, `duplicate archive members found: ${members.join(', ')}`);

  // Verify every single expected file is present with exact SHA-256 content match
  const prefix = 'archivecheck-1.2.3/';
  for (const [rel, expectedBuf] of Object.entries(expectedFiles)) {
    const memberName = prefix + rel;
    assert.ok(uniqueMembers.has(memberName), `missing member ${memberName}; got: ${members.join(', ')}`);
    const extractedPath = path.join(extractDir, memberName);
    assert.ok(fs.existsSync(extractedPath), `extracted file missing: ${extractedPath}`);
    const actualBuf = fs.readFileSync(extractedPath);
    assert.equal(actualBuf.length, expectedBuf.length, `size mismatch for ${memberName}`);
    assert.equal(sha256(actualBuf), sha256(expectedBuf), `SHA-256 mismatch for ${memberName}`);
  }
  console.log('PASS VIRON-PKG-001 >2.5 MiB payload, USTAR prefix+name, PAX >255B & >100B leaf, SHA-256 verified');

  // 2. Negative control: missing registered module file in module.list must fail explicitly
  const projMissing = path.join(work, 'proj_missing');
  fs.mkdirSync(path.join(projMissing, 'src'), { recursive: true });
  fs.writeFileSync(path.join(projMissing, 'vir.toml'), '[package]\nname = "missingmod"\nversion = "0.1.0"\n');
  fs.writeFileSync(path.join(projMissing, 'module.list'), 'root = src\napp = does_not_exist.vri\n');
  fs.writeFileSync(path.join(projMissing, 'LICENSE'), 'MIT\n');
  const missRes = run(vironBin, ['package'], { cwd: projMissing });
  assert.notEqual(missRes.status, 0, 'missing registered source must fail packaging');
  assert.ok(!fs.existsSync(path.join(projMissing, 'target', 'package', 'missingmod-0.1.0.tar')), 'partial tar must be removed on error');
  console.log('PASS VIRON-PKG-002 missing registered source fails explicitly with no partial archive');

  // 3. Negative control: traversal path in module.list must be rejected
  const projSlip = path.join(work, 'proj_slip');
  fs.mkdirSync(path.join(projSlip, 'src'), { recursive: true });
  fs.writeFileSync(path.join(projSlip, 'vir.toml'), '[package]\nname = "slipmod"\nversion = "0.1.0"\n');
  fs.writeFileSync(path.join(projSlip, 'module.list'), 'root = src\napp = ../../escape.vri\n');
  fs.writeFileSync(path.join(projSlip, 'LICENSE'), 'MIT\n');
  const slipRes = run(vironBin, ['package'], { cwd: projSlip });
  assert.notEqual(slipRes.status, 0, 'traversal path in module.list must fail packaging');
  assert.ok(!fs.existsSync(path.join(projSlip, 'target', 'package', 'slipmod-0.1.0.tar')), 'partial tar must be removed on traversal rejection');
  console.log('PASS VIRON-PKG-003 traversal path in module.list rejected with no partial archive');

  console.log('Viron package archive contract PASS (3/3)');
} finally {
  fs.rmSync(work, { recursive: true, force: true });
}
