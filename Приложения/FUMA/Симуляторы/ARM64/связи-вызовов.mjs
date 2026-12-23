// Адаптер стенда для линейной истории, проверенной командой fum-history причины.
// Эталон используется только при сравнении результата гостя.
import { readFileSync, writeFileSync } from 'node:fs';
import { createHash } from 'node:crypto';
import assert from 'node:assert/strict';

const [segment, reference, expected] = process.argv.slice(2);
const bytes = readFileSync(segment);
const hash = data => createHash('sha256').update(data).digest();
const json = data => JSON.parse(new TextDecoder('utf-8', {fatal:true}).decode(data));
assert.equal(bytes.subarray(0, 8).toString(), 'FUMOBS01');
let pos = 8, sequence = 0n, chain = hash(bytes.subarray(0, 8));
function frame(kind) {
  const prefix = bytes.subarray(pos, pos + 24);
  assert.equal(prefix.subarray(0, 4).toString(), 'OBS1');
  assert.equal(prefix.readUInt32BE(4), kind << 24);
  assert.equal(prefix.readBigUInt64BE(16), sequence++);
  assert.deepEqual(hash(prefix), bytes.subarray(pos + 24, pos + 56));
  const start = pos + 56, payload = start + prefix.readUInt32BE(8);
  const end = payload + prefix.readUInt32BE(12);
  assert.ok(end + 32 <= bytes.length);
  chain = hash(Buffer.concat([chain, prefix, bytes.subarray(start, end)]));
  pos = end + 32;
  assert.deepEqual(chain, bytes.subarray(end, pos));
  return [json(bytes.subarray(start, payload)), bytes.subarray(payload, end)];
}

const names = [], links = new Map(), definitions = new Set();
function resolve(ref) {
  const name = 'версия:' + ref.номер + ':' + ref.хэшЗаписи;
  assert.equal(names[ref.номер], name);
  return name;
}
while (pos < bytes.length) {
  const n = names.length;
  const [begin] = frame(1);
  assert.equal(begin.источник, 'история-версий-FUMA');
  assert.equal(begin.идентификатор, 'версия-' + n);
  const parts = [];
  while (bytes[pos + 4] === 2) parts.push(frame(2)[1]);
  const [commit] = frame(3);
  const raw = Buffer.concat(parts);
  assert.deepEqual(commit, {размер:raw.length, фрагменты:parts.length, хэш:hash(raw).toString('hex')});
  const record = json(raw), parents = new Set();
  if (!n) {
    assert.ok(record.основание?.план);
  } else {
    assert.equal(record.команда, 'сохранить');
    assert.deepEqual(record.решение.продолжение, {родитель:n-1, потомок:n});
    parents.add(names[n-1]);
    if (record.снимок.определение) definitions.add(n);
    else {
      const call = record.снимок.вызов._0;
      assert.equal(call.предшественник, n-1);
      assert.ok(definitions.has(call.определение.номер));
      parents.add(resolve(call.определение));
    }
  }
  names.push('версия:' + n + ':' + commit.хэш);
  links.set(names[n], [...parents]);
}
const root = resolve(json(readFileSync(reference)));
assert.equal(root, names.at(-1));
const page = Buffer.alloc(4096);
page.write('FLK1');
let offset = 4;
function word(x) { offset = page.writeUInt16LE(x, offset); }
function address(name) {
  const data = Buffer.from(name);
  assert.ok(data.length <= 256);
  word(data.length);
  page.set(data, offset);
  offset += data.length;
}
for (const name of [...names].sort()) {
  address(name);
  word(links.get(name).length);
  links.get(name).forEach(address);
}
word(0);
writeFileSync('archive-links.raw', page, {flag:'wx'});
console.log(JSON.stringify([{
  вход:{раздел:'причины', состояние:{ревизия:names.length-1, корень:root}},
  снимокСвязей:'диск', запросыСвязей:[...names].reverse(),
  ожидание:{ревизия:names.length-1, статус:'доступно', значение:json(readFileSync(expected))}
}]));
