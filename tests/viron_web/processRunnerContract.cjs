// VIRON-ISS-0006: executes native processRunnerContract under an environment
// exceeding both legacy ceilings (>64 KiB value and >510 entries).
const assert = require('node:assert/strict');
const path = require('node:path');
const { spawnSync } = require('node:child_process');

const bin = path.resolve(process.argv[2]);
const env = { ...process.env };
env.VIRON_BIG_ENV = 'A' + 'B'.repeat(69998) + 'Z';
for (let i = 0; i < 650; i++) {
  env[`VIRON_MANY_${String(i).padStart(3, '0')}`] = `ok-${String(i).padStart(3, '0')}`;
}

const res = spawnSync(bin, [], { env, encoding: 'utf8', timeout: 30000 });
if (res.error) throw res.error;
assert.equal(res.status, 0, `processRunnerContract failed with exit ${res.status}: stdout=${res.stdout} stderr=${res.stderr}`);
assert.equal(res.stdout.trim(), 'Viron process runner contract PASS');
console.log(res.stdout.trim());
