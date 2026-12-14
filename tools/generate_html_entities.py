#!/usr/bin/env python3
"""Offline WHATWG data generation; native Vir fixtures perform verification."""
from pathlib import Path
import hashlib
import json

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / 'stdlib/html-data/2026-10-27/entities.json'
entries = sorted((name[1:], value['codepoints']) for name, value in json.loads(DATA.read_text()).items())
width = max(len(name) for name, _ in entries)
stride = width + 14
out = ['# Generated from pinned WHATWG entities.json; do not edit.', 'include types',
       f'const HTML_ENTITY_MAX_NAME = {width}', f'const HTML_ENTITY_COUNT = {len(entries)}',
       'func htmlEntityRecord(index: int) -> int:']
for start in range(0, len(entries), 128):
    packed = ''.join(name.ljust(width) + f'{len(name):02X}' + ''.join(f'{cp:06X}' for cp in cps + [0] * (2-len(cps))) for name, cps in entries[start:start+128])
    out += [f'    if index >= {start} & index < {min(start+128,len(entries))} do',
            f'        let data = "{packed}"',
            f'        out ((data as ptr) as int) + (index - {start}) * {stride}', '    end']
out += ['    out 0', 'end.', 'func htmlEntityHex:', '    in data: int; offset: int; count: int',
        '    var value = 0; index = 0', '    when index < count loop',
        '        let digit = native_read_u8(data, offset + index)',
        '        if digit <= 57 do value = value * 16 + digit - 48',
        '        else value = value * 16 + digit - 55 end',
        '        index = index + 1', '    end', '    out value', 'end.',
        'func htmlEntityFind:', '    in data: int; offset: int; count: int',
        f'    var low = 0; high = {len(entries)}', '    when low < high loop',
        '        let mid = low + (high - low) / 2; entryAddress = htmlEntityRecord(mid)',
        f'        let entryLength = htmlEntityHex(entryAddress, {width}, 2)',
        '        var index = 0; order = 0',
        '        when index < count & index < entryLength loop',
        '            let a = native_read_u8(data, offset + index); b = native_read_u8(entryAddress, index)',
        '            if a < b do order = -1; break end', '            if a > b do order = 1; break end',
        '            index = index + 1', '        end',
        '        if order == 0 do', '            if count < entryLength do order = -1',
        '            eif count > entryLength do order = 1 end', '        end',
        '        if order < 0 do high = mid', '        eif order > 0 do low = mid + 1',
        '        else out entryAddress end', '    end', '    out 0', 'end.',
        'func htmlEntityScalar(entryAddress: int, part: int) -> int:',
        f'    out htmlEntityHex(entryAddress, {width+2} + part * 6, 6)', 'end.',
        'export HTML_ENTITY_MAX_NAME, HTML_ENTITY_COUNT, htmlEntityFind, htmlEntityScalar', '']
target = ROOT / 'stdlib/vir/html/entities.vri'
target.parent.mkdir(parents=True, exist_ok=True)
target.write_text('\n'.join(out))
(DATA.parent / 'SHA256.json').write_text(json.dumps({'entities.json':hashlib.sha256(DATA.read_bytes()).hexdigest()},indent=2)+'\n')

# Encode the source corpus verbatim; the native fixture executes every row.
template = (ROOT / 'tools/html_entities_runner.vri.in').read_text()
calls = []
for start in range(0, len(entries), 128):
    packed = ''.join(f'{len(name):02X}'+name+f'{len(cps):01X}'+''.join(f'{cp:06X}' for cp in cps) for name, cps in entries[start:start+128])
    calls.append(f'    entityVectors("{packed}", {len(entries[start:start+128])})')
(ROOT / 'tests/strict_v2/html_entities_corpus_e2e.vri').write_text(template.replace('@CALLS@','\n'.join(calls)).replace('@COUNT@',str(len(entries))))
