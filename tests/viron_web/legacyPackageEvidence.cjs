// Manual evidence collector for OPEN VIRON-ISS-0005; never treats the legacy
// package command's exit status as proof of a complete archive.
const fs = require('node:fs');
const os = require('node:os');
const path = require('node:path');
const { spawnSync } = require('node:child_process');
const root = fs.mkdtempSync(path.join(os.tmpdir(), 'viron-legacy-package-'));
try {
  fs.mkdirSync(path.join(root, 'src'));
  fs.writeFileSync(path.join(root, 'vir.toml'), '[package]\nname = "evidence"\nversion = "0.1.0"\n');
  fs.writeFileSync(path.join(root, 'module.list'), 'root = src\napp = main.vri\n');
  fs.writeFileSync(path.join(root, 'LICENSE'), 'test fixture\n');
  fs.writeFileSync(path.join(root, 'src', 'main.vri'), '#'.repeat(2500000));
  const result = spawnSync(path.resolve(process.argv[2]), ['package'], { cwd: root, encoding: 'utf8', timeout: 15000 });
  const directory = path.join(root, 'target', 'package');
  const archive = fs.existsSync(directory) && fs.readdirSync(directory).find(name => name.endsWith('.tar'));
  const file = archive && path.join(directory, archive);
  if (!file || !fs.existsSync(file)) throw new Error(`No tar was written: ${result.stdout}\n${result.stderr}`);
  const bytes = fs.readFileSync(file);
  const names = [];
  for (let offset = 0; offset + 512 <= bytes.length && bytes[offset];) {
    names.push(bytes.subarray(offset, offset + 100).toString().split('\0')[0]);
    const size = parseInt(bytes.subarray(offset + 124, offset + 136).toString().replace(/\0.*$/, '').trim(), 8);
    offset += 512 + Math.ceil(size / 512) * 512;
  }
  console.log(JSON.stringify({ sourceBytes: 2500000, tarBytes: bytes.length, commandExit: result.status, members: names, mainPresent: names.some(name => name.endsWith('/main.vri')) }, null, 2));
} finally { fs.rmSync(root, { recursive: true, force: true }); }
