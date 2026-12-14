const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');

const root = path.resolve(__dirname, '../..');
const data = path.join(root, 'stdlib/unicode-data/17.0.0');
const sets = {
  alpha: new Uint8Array(0x110000),
  digit: new Uint8Array(0x110000),
  space: new Uint8Array(0x110000),
};
let first;
for (const line of fs.readFileSync(path.join(data, 'UnicodeData.txt'), 'utf8').split(/\r?\n/)) {
  if (!line) continue;
  const row = line.split(';');
  const codepoint = parseInt(row[0], 16);
  if (row[1].endsWith(', First>')) {
    first = codepoint;
    continue;
  }
  const start = row[1].endsWith(', Last>') ? first : codepoint;
  assert.notEqual(start, undefined, 'Unpaired UnicodeData range');
  first = undefined;
  if (['Lu', 'Ll', 'Lt', 'Lm', 'Lo'].includes(row[2])) sets.alpha.fill(1, start, codepoint + 1);
  if (row[2] === 'Nd') sets.digit.fill(1, start, codepoint + 1);
}
for (const line of fs.readFileSync(path.join(data, 'PropList.txt'), 'utf8').split(/\r?\n/)) {
  const fields = line.split('#', 1)[0].split(';').map(value => value.trim());
  if (fields[1] !== 'White_Space') continue;
  const bounds = fields[0].split('..').map(value => parseInt(value, 16));
  sets.space.fill(1, bounds[0], (bounds[1] ?? bounds[0]) + 1);
}

const lines = fs.readFileSync(process.argv[2], 'utf8').trimEnd().split(/\r?\n/);
assert.equal(lines.length, 12, 'Expected exactly six exported scalar classes');
const classes = new Map();
for (let index = 0; index < lines.length; index += 2) {
  assert(!classes.has(lines[index]), 'Duplicate exported atom');
  assert(!/\\[pP]\{/.test(lines[index + 1]), 'Export depends on consumer Unicode tables');
  classes.set(lines[index], new RegExp(`^(?:${lines[index + 1]})$`, 'u'));
}
let comparisons = 0;
for (const [name, expected] of Object.entries(sets)) {
  const positive = classes.get(`@${name}`);
  const negative = classes.get(`@-${name}`);
  assert(positive && negative, `Missing ${name} polarity`);
  for (let codepoint = 0; codepoint <= 0x10FFFF; codepoint += 1) {
    if (codepoint >= 0xD800 && codepoint <= 0xDFFF) continue;
    const text = String.fromCodePoint(codepoint);
    const member = expected[codepoint] === 1;
    assert.equal(positive.test(text), member, `${name} U+${codepoint.toString(16)}`);
    assert.equal(negative.test(text), !member, `-${name} U+${codepoint.toString(16)}`);
    comparisons += 2;
  }
  // UTF-16 lone surrogates are not Unicode scalars, including under negation.
  for (const codepoint of [0xD800, 0xDBFF, 0xDC00, 0xDFFF]) {
    const text = String.fromCharCode(codepoint);
    assert.equal(positive.test(text), false);
    assert.equal(negative.test(text), false);
  }
}
assert.equal(comparisons, 6672384);
console.log(`PASS Unicode 17 regex sets: ${comparisons} comparisons; consumer Unicode ${process.versions.unicode}`);
