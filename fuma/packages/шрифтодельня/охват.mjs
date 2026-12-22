import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import assert from 'node:assert/strict';

const font = readFileSync(process.argv[2]);
const scripts = readFileSync(process.argv[3]);
assert.equal(createHash('sha256').update(scripts).digest('hex'),
  '0071fd81b6aeae25f6e8bce8efec3066a6476a91b49bdb2f52dc76e817862a6a',
  'Изменился Scripts.txt Unicode 18.0.0. Проверьте новую версию и изменения охвата.');
const u16 = i => font.readUInt16BE(i);
const u32 = i => font.readUInt32BE(i);
const tables = new Map();
for (let i=0; i<u16(4); i++) {
  const pos = 12 + 16*i;
  tables.set(font.toString('ascii', pos, pos+4), u32(pos+8));
}
const count = u16(tables.get('maxp')+4);
const base = tables.get('cmap');
const glyphs = new Map();
for (let i=0; i<u16(base+2); i++) {
  const record = base+4+i*8;
  if (u16(record)!==0 && !(u16(record)===3 && [1,10].includes(u16(record+2)))) continue;
  const start = base + u32(record+4);
  assert.equal(u16(start),4,'Для новой карты нужен отдельный разбор');
  const n = u16(start+6)/2;
  for (let j=0; j<n; j++) {
    const end = start+14+2*j;
    const first = u16(end+2*n+2);
    const delta = u16(end+4*n+2);
    const ptr = end+6*n+2;
    for (let c=first; c<=u16(end) && c<65535; c++) {
      const raw = u16(ptr) ? u16(ptr+u16(ptr)+2*(c-first)) : c;
      const gid = raw || !u16(ptr) ? (raw+delta)&65535 : 0;
      if (!gid) continue;
      assert(gid<count);
      if (glyphs.has(c)) assert.equal(glyphs.get(c),gid);
      glyphs.set(c,gid);
    }
  }
}
assert(glyphs.has(45) && glyphs.has(0x2212));
assert.equal(glyphs.get(45),glyphs.get(0x2010));
assert.notEqual(glyphs.get(45),glyphs.get(0x2212));
const rows = new Map();
for (const line of scripts.toString().split('\n')) {
  const m = /^([0-9A-F]+)(?:\.\.([0-9A-F]+))?\s*;\s*(\w+)/.exec(line);
  if (!m) continue;
  const [,a,b=a,name] = m;
  const row = rows.get(name) ?? [0,0];
  for (let c=parseInt(a,16); c<=parseInt(b,16); c++) {
    row[1]++;
    if (glyphs.has(c)) row[0]++;
  }
  rows.set(name,row);
}
assert.deepEqual(rows.get('Braille'),[256,256]);
assert(rows.get('Ogham')[0]>=21);
console.log('Группа Script\tВ карте\tВ UCD');
for (const [name,row] of [...rows].sort()) console.log([name,...row].join('\t'));
console.error(rows.size,'групп,',glyphs.size,'кодов,',new Set(glyphs.values()).size,'глифов');
