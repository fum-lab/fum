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

// Перепаковка проверенных записей для сравнения двух читателей.
// Пересчитываем всю цепочку и для ошибочных метаданных фрагментов.
function fragmented(records, fault) {
  const output = [bytes.subarray(0,8)];
  let previous = hash(output[0]), number = 0n;
  function emit(kind, header, payload = Buffer.alloc(0)) {
    const body = Buffer.from(JSON.stringify(header));
    const prefix = Buffer.alloc(24);
    prefix.write('OBS1');
    prefix[4] = kind;
    prefix.writeUInt32BE(body.length,8);
    prefix.writeUInt32BE(payload.length,12);
    prefix.writeBigUInt64BE(number++,16);
    previous = hash(Buffer.concat([previous,prefix,body,payload]));
    output.push(prefix,hash(prefix),body,payload,previous);
  }
  for (const {begin,raw,commit} of records) {
    emit(1,begin);
    // Разрез после первого байта кириллической буквы, затем перед последней скобкой.
    const cuts = [0,3,raw.length-1,raw.length];
    for (let i=0; i<3; ++i) {
      const header = {номер:i, смещение:cuts[i]};
      if (i===1 && (fault==='номер' || fault==='смещение')) ++header[fault];
      emit(2,header,raw.subarray(cuts[i],cuts[i+1]));
    }
    emit(3,{...commit,фрагменты:fault==='число' ? 2 : 3});
  }
  return Buffer.concat(output);
}

const records = [];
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
  records.push({begin,raw,commit});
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
if (reference === '--ветвь') {
  assert.equal(records.length,3);
  const call = json(records[2].raw);
  function append(n, value) {
    const raw = Buffer.from(JSON.stringify(value));
    const begin = {...records[2].begin, время:'порядок-'+n, идентификатор:'версия-'+n};
    const commit = {размер:raw.length, фрагменты:3, хэш:hash(raw).toString('hex')};
    records.push({begin,raw,commit});
    return {номер:n,хэшЗаписи:commit.хэш};
  }
  append(3,{команда:'отменить',решение:{добавить:false,из:2,исход:'отменено',куда:1,
    продолжение:{потомок:2,родитель:1}}});
  call.решение.куда = call.решение.продолжение.потомок = 4;
  const ref = append(4,call);
  writeFileSync('branch.fumobs',fragmented(records),{flag:'wx'});
  writeFileSync('branch.json',JSON.stringify(ref),{flag:'wx'});
  append(5,{команда:'повторить',решение:{добавить:false,из:4,исход:'нет-продолжения',куда:4}});
  writeFileSync('noop.fumobs',fragmented(records),{flag:'wx'});
  records.pop();
  append(5,{команда:'отменить',решение:{добавить:false,из:4,исход:'отменено',куда:1,
    продолжение:{потомок:4,родитель:1}}});
  for (const [mode, child, explicit] of [['selected',2,true],['preferred',4,false],['wrong',2,false]]) {
    append(6,{...(explicit ? {ветвь:child} : {}),команда:'повторить',
      решение:{добавить:false,из:1,исход:'повторено',куда:child,продолжение:{потомок:child,родитель:1}}});
    writeFileSync(mode+'.fumobs',fragmented(records),{flag:'wx'});
    if (explicit) {
      call.решение.из = call.решение.продолжение.родитель = call.снимок.вызов._0.предшественник = child;
      call.решение.куда = call.решение.продолжение.потомок = 7;
      append(7,call);
      append(8,{команда:'отменить',решение:{добавить:false,из:7,исход:'отменено',куда:child,
        продолжение:{потомок:7,родитель:child}}});
      writeFileSync('undo.fumobs',fragmented(records),{flag:'wx'});
      records.splice(7);
    }
    records.pop();
  }
  // Отмена определения 1 до основания. У двух одинаковых определений разные адреса.
  append(6,{команда:'отменить',решение:{добавить:false,из:1,исход:'отменено',куда:0,
    продолжение:{потомок:1,родитель:0}}});
  const definition = json(records[1].raw);
  definition.решение.куда = definition.решение.продолжение.потомок = 7;
  const local = append(7,definition);
  const invocation = call.снимок.вызов._0;
  call.решение.из = call.решение.продолжение.родитель = invocation.предшественник = 7;
  call.решение.куда = call.решение.продолжение.потомок = 8;
  for (const [mode, origin] of [['sibling',invocation.определение],['local',local]]) {
    invocation.определение = origin;
    const root = append(8,call);
    writeFileSync(mode+'.json',JSON.stringify(root),{flag:'wx'});
    writeFileSync(mode+'.fumobs',fragmented(records),{flag:'wx'});
    records.pop();
  }
  process.exit(0);
}
const root = resolve(json(readFileSync(reference)));
assert.equal(root, names.at(-1));
if (process.argv[5] === '--фрагменты') {
  for (const mode of ['целый','номер','смещение','число'])
    writeFileSync(mode+'.fumobs',fragmented(records,mode),{flag:'wx'});
}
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
