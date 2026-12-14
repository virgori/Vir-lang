const { readFileSync } = require('node:fs');
const lines = readFileSync(process.argv[2], 'utf8').trimEnd().split(/\r?\n/);
if (lines.length % 4 !== 0) throw new Error('Incomplete parity records');
let failures = 0;
for (let index = 0; index < lines.length; index += 4) {
  const [atom, text, nativeValue, source] = lines.slice(index, index + 4);
  if (!['true', 'false', '1', '0'].includes(nativeValue)) {
    throw new Error(`Invalid native result: ${nativeValue}`);
  }
  const nativeMatch = nativeValue === 'true' || nativeValue === '1';
  const regexMatch = new RegExp(`^(?:${source})$`, 'u').test(text);
  const equal = nativeMatch === regexMatch;
  if (!equal) failures += 1;
  const codepoint = text.codePointAt(0).toString(16).toUpperCase();
  console.log(`${atom} U+${codepoint}: native=${nativeMatch} regex=${regexMatch} ${equal ? 'PASS' : 'FAIL'}`);
}
console.log(`FAILED_CHECKS ${failures}`);
process.exitCode = failures === 0 ? 0 : 1;
