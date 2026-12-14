const { readFileSync } = require('node:fs');
const lines = readFileSync(process.argv[2], 'utf8').trimEnd().split(/\r?\n/);
const samples = new Map([
  ['@cjk', '中'], ['@hangul', '한'], ['@hiragana', 'あ'],
  ['@katakana', 'ア'], ['@alpha', 'Ω'], ['@digit', '১'],
  ['@space', ' '], ['@-cjk', '😀'],
]);
let failures = 0;
for (let index = 0; index < lines.length; index += 2) {
  const atom = lines[index];
  const source = lines[index + 1];
  try {
    const expression = new RegExp(`^(?:${source})$`, 'u');
    if (!expression.test(samples.get(atom))) {
      failures += 1;
      console.log(`${atom}: FAIL expected scalar did not match`);
    } else if (atom === '@alpha' && expression.test('\u0345')) {
      failures += 1;
      console.log(`${atom}: FAIL U+0345 is Mn, not category L`);
    } else {
      console.log(`${atom}: PASS`);
    }
  } catch (error) {
    failures += 1;
    console.log(`${atom}: FAIL ${error.name}: ${error.message}`);
  }
}
console.log(`FAILED_CHECKS ${failures}`);
process.exitCode = failures === 0 ? 0 : 1;
