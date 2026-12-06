import assert from 'node:assert/strict';
import {createHash} from 'node:crypto';
import {readFileSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';

const readJson = path => JSON.parse(readFileSync(path, 'utf8'));
const here = path => new URL(path, import.meta.url);
const fixture = readJson(here('./ожидания-потока-графем.json'));
const sources = readJson(here('./источники.json'));
const segmenter = new Intl.Segmenter('und', {granularity: 'grapheme'});
const options = new Map();
for (let i = 2; i < process.argv.length; i += 2) {
  const name = process.argv[i];
  assert(['--ucd', '--наблюдения', '--векторы'].includes(name) &&
    process.argv[i + 1] && !options.has(name), 'Ожидался уникальный параметр со значением');
  options.set(name, process.argv[i + 1]);
}
assert.equal(fixture.ucd, sources.ucd);

function offsets(scalars) {
  const bytes = [0];
  for (const scalar of scalars)
    bytes.push(bytes.at(-1) + Buffer.byteLength(String.fromCodePoint(scalar)));
  return bytes;
}

function platformBoundaries(scalars) {
  let total = 0;
  const boundaries = [0];
  for (const {segment} of segmenter.segment(String.fromCodePoint(...scalars))) {
    total += [...segment].length;
    boundaries.push(total);
  }
  return boundaries;
}

function verifiedSource(directory, name) {
  const entry = sources.файлы.find(file => file.файл === name);
  assert(entry, name);
  const bytes = readFileSync(join(directory, name));
  assert.equal(bytes.length, entry.байты, name);
  assert.equal(createHash('sha256').update(bytes).digest('hex'), entry.sha256, name);
  return bytes.toString('utf8');
}

function requireProperty(source, scalar, property) {
  const found = source.split(/\r?\n/).some(line => {
    const [range, ...fields] = line.split('#')[0].split(';').map(part => part.trim());
    if (fields.join(';') !== property) return false;
    const [first, last = first] = range.split('..').map(hex => Number.parseInt(hex, 16));
    return first <= scalar && scalar <= last;
  });
  assert(found, `U+${scalar.toString(16).toUpperCase()} не имеет ожидаемого свойства ${property}`);
}

if (options.has('--ucd')) {
  const reportedVersion = process.versions.unicode.split('.');
  while (reportedVersion.length < 3) reportedVersion.push('0');
  assert.equal(reportedVersion.join('.'), fixture.ucd, 'Для официального набора нужна та же версия Unicode в ICU');
  const directory = options.get('--ucd');
  const gcb = verifiedSource(directory, 'auxiliary/GraphemeBreakProperty.txt');
  const incb = verifiedSource(directory, 'DerivedCoreProperties.txt');
  const emoji = verifiedSource(directory, 'emoji/emoji-data.txt');
  for (const [scalar, value] of [[0x1f1e6, 'Regional_Indicator'], [0x1f1e7, 'Regional_Indicator'],
    [0x0308, 'Extend'], [0x0301, 'Extend'], [0x200d, 'ZWJ'], [0x000d, 'CR'],
    [0x000a, 'LF'], [0x0600, 'Prepend']])
    requireProperty(gcb, scalar, value);
  for (const [scalar, value] of [[0x0915, 'Consonant'], [0x0924, 'Consonant'],
    [0x093c, 'Extend'], [0x094d, 'Linker']])
    requireProperty(incb, scalar, `InCB;${value}`);
  for (const scalar of [0x1f469, 0x1f4bb]) requireProperty(emoji, scalar, 'Extended_Pictographic');

  const official = verifiedSource(directory, 'auxiliary/GraphemeBreakTest.txt');
  let count = 0;
  for (const line of official.split(/\r?\n/)) {
    const value = line.split('#')[0].trim();
    if (!value) continue;
    const scalars = [], boundaries = [];
    for (const token of value.split(/\s+/)) {
      if (token === '÷') boundaries.push(scalars.length);
      else if (token !== '×') scalars.push(Number.parseInt(token, 16));
    }
    assert.deepEqual(platformBoundaries(scalars), boundaries, `Официальный вектор ${count + 1}`);
    ++count;
  }
  assert(count > 0);
  process.stdout.write(`Проверены свойства и ${count} официальных векторов Unicode ${fixture.ucd}.\n`);
}

const vectors = [];
const names = new Set();
for (const sample of fixture.случаи) {
  const id = sample.идентификатор;
  assert(!names.has(id), id);
  names.add(id);
  const scalars = sample.серии.flatMap(({скаляр, повторы}) => {
    assert(Number.isInteger(скаляр) && скаляр >= 0 && скаляр <= 0x10ffff &&
      (скаляр < 0xd800 || скаляр > 0xdfff), id);
    assert(Number.isInteger(повторы) && повторы > 0, id);
    return Array(повторы).fill(скаляр);
  });
  assert(scalars.length > 64, id);
  const bytes = offsets(scalars);
  const {границы: expected, 'границы-utf8': expectedBytes} = sample.ожидание;
  assert.deepEqual(platformBoundaries(scalars), expected, id);
  assert.deepEqual(expected.map(index => bytes[index]), expectedBytes, id);

  const schemes = new Set();
  let insideCluster = false;
  for (const scheme of sample.разбиения) {
    assert(!schemes.has(scheme.имя), id);
    schemes.add(scheme.имя);
    const cuts = scheme.разрезы ?? Array.from({length: Math.floor((scalars.length - 1) / scheme.шаг)},
      (_, index) => (index + 1) * scheme.шаг);
    const limits = [0, ...cuts, scalars.length];
    assert(cuts.length > 0, scheme.имя);
    insideCluster ||= cuts.some(index => !expected.includes(index));
    const blocks = limits.slice(1).map((end, i) => {
      const start = limits[i];
      assert(Number.isInteger(end) && end > start && end - start <= 64,
        `${id}/${scheme.имя}: блок вне диапазона 1…64`);
      return scalars.slice(start, end);
    });
    vectors.push({
      идентификатор: id, разбиение: scheme.имя, ucd: fixture.ucd, блоки: blocks,
      разрезы: cuts, 'разрезы-utf8': cuts.map(index => bytes[index]),
      ожидание: sample.ожидание,
    });
  }
  assert(insideCluster, `${id}: отсутствует разрез внутри кластера`);
}

if (options.has('--векторы')) {
  writeFileSync(options.get('--векторы'), JSON.stringify(vectors, null, 2) + '\n', {flag: 'wx'});
}
if (options.has('--наблюдения')) {
  const found = readJson(options.get('--наблюдения'));
  assert(Array.isArray(found) && found.length === vectors.length, 'Число наблюдений');
  for (const vector of vectors) {
    const matches = found.filter(row => row.идентификатор === vector.идентификатор &&
      row.разбиение === vector.разбиение);
    const id = `${vector.идентификатор}/${vector.разбиение}`;
    assert.equal(matches.length, 1, id);
    const {границы, 'границы-utf8': bytes} = matches[0];
    assert.deepEqual({границы, 'границы-utf8': bytes}, vector.ожидание, id);
  }
}
process.stdout.write(`Проверено ${fixture.случаи.length} длинных входов и ${vectors.length} разбиений; ICU ${process.versions.icu}, Unicode ${process.versions.unicode}.\n`);
