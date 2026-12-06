// Проекция официальных ожиданий, независимая от реализации Unicode-операторов.
import {createHash} from 'node:crypto';
import {readFileSync, writeFileSync} from 'node:fs';
import {basename, join} from 'node:path';

const [directory] = process.argv.slice(2);
if (!directory) throw new Error('Нужен каталог проверенных исходных файлов и интервалов UCD');
const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const contract = JSON.parse(readFileSync(new URL('./контракт.json', import.meta.url), 'utf8'));
const sizes = Object.values(contract.нормализация['индексы-ответов-от-нуля']);
if (contract.ucd !== manifest.ucd || contract.cldr !== manifest.cldr || sizes.length !== 4 ||
    sizes.some(indices => indices.length !== 5 || indices.some(index => !Number.isInteger(index) || index < 0 || index > 4))) {
  throw new Error('Несогласованный контракт');
}
const decode = bytes => new TextDecoder('utf-8', {fatal: true, ignoreBOM: true}).decode(bytes);
const sha256 = bytes => createHash('sha256').update(bytes).digest('hex');
const isScalar = value => Number.isInteger(value) && value >= 0 && value <= 0x10ffff &&
  (value < 0xd800 || value > 0xdfff);

function scalar(hex, where) {
  const value = Number.parseInt(hex, 16);
  if (!/^[0-9A-F]{4,6}$/.test(hex) || !isScalar(value)) throw new Error(`${where}: неверный скаляр`);
  return value;
}

function readVectors(file) {
  const bytes = readFileSync(join(directory, file.файл));
  if (bytes.length !== file.байты || sha256(bytes) !== file.sha256) throw new Error(`${file.файл}: контрольная сумма`);
  const lines = decode(bytes).split('\n');
  const expectedHeader = '# ' + basename(file.файл, '.txt') + '-' + manifest.ucd + '.txt';
  if (lines[0] !== expectedHeader) throw new Error(`${file.файл}: версия заголовка`);
  let offset = 0;
  const records = [];
  for (const [index, raw] of lines.entries()) {
    const address = {строка: index + 1, байт: offset};
    offset += Buffer.byteLength(raw) + 1;
    const value = raw.split('#', 1)[0].trim();
    if (value) records.push({value, address});
  }
  return {lines, records};
}

const byteLengthOfScalar = value => value < 0x80 ? 1 : value < 0x800 ? 2 : value < 0x10000 ? 3 : 4;
const byteLengthOfSequence = points => points.reduce((total, point) => total + byteLengthOfScalar(point), 0);
function breaks(file, input) {
  const vectors = input.records.map(({value, address}) => {
    const cells = value.split(/\s+/);
    const where = `${file}:${address.строка}`;
    if (cells.length < 3 || cells.length % 2 !== 1 || cells[0] !== '÷' || cells.at(-1) !== '÷') {
      throw new Error(`${where}: границы записи`);
    }
    const points = [];
    const scalarBreaks = [];
    const byteBreaks = [];
    let offset = 0;
    for (let index = 0; index < cells.length; index += 2) {
      const boundary = cells[index];
      if (boundary === '÷') {
        scalarBreaks.push(points.length);
        byteBreaks.push(offset);
      } else if (boundary !== '×') {
        throw new Error(`${where}: маркер границы`);
      }
      if (index + 1 < cells.length) {
        const point = scalar(cells[index + 1], where);
        points.push(point);
        offset += byteLengthOfScalar(point);
      }
    }
    return {источник: address, скаляры: points, границы: scalarBreaks, 'границы-utf8': byteBreaks};
  });
  const declared = input.lines.find(line => line.startsWith('# Lines: '));
  if (declared !== '# Lines: ' + vectors.length) throw new Error(`${file}: счётчик строк`);
  return vectors;
}

function normalization(file, input) {
  const sections = [];
  const vectors = [];
  for (const {value, address} of input.records) {
    const where = `${file}:${address.строка}`;
    if (value.startsWith('@Part')) {
      if (value !== '@Part' + sections.length || sections.length === 6) throw new Error(`${where}: раздел`);
      sections.push(0);
      continue;
    }
    const part = sections.length - 1;
    const columns = value.split(';');
    if (part < 0 || columns.length !== 6 || columns.pop().trim() !== '') throw new Error(`${where}: столбцы`);
    const sequences = columns.map(column => column.trim().split(/\s+/).map(hex => scalar(hex, where)));
    if (part === 1 && sequences[0].length !== 1) throw new Error(`${where}: вход Part 1`);
    vectors.push({источник: address, часть: part, столбцы: sequences});
    sections[part] += 1;
  }
  if (sections.length !== 6 || sections.includes(0)) throw new Error(`${file}: состав разделов`);
  return {vectors, sections};
}

function writeLines(file, vectors) {
  const content = vectors.map(value => JSON.stringify(value)).join('\n') + '\n';
  writeFileSync(join(directory, file), content);
  return sha256(content);
}

const same = (left, right) => JSON.stringify(left) === JSON.stringify(right);
const witnesses = contract.свидетели;
function verifyBreakWitnesses(vectors) {
  for (const {вход, ожидание} of witnesses.filter(item => item.оператор === 'графемы')) {
    if (вход.скаляры.length === 0) {
      if (!same(ожидание, {границы: [0], 'границы-utf8': [0]})) throw new Error('Граница пустого входа');
      continue;
    }
    if (!vectors.some(vector => same(вход.скаляры, vector.скаляры) &&
        same(ожидание.границы, vector.границы) && same(ожидание['границы-utf8'], vector['границы-utf8']))) {
      throw new Error('Свидетель UAX #29 отсутствует в официальных ожиданиях');
    }
  }
}
function verifyNormalizationWitnesses(vectors) {
  const columns = contract.нормализация['индексы-ответов-от-нуля'];
  for (const {вход, ожидание} of witnesses.filter(item => item.оператор === 'нормализация')) {
    if (!vectors.some(vector => vector.столбцы.some((column, index) =>
      same(column, вход.скаляры) && same(vector.столбцы[columns[вход.форма][index]], ожидание.скаляры)))) {
      throw new Error('Свидетель UAX #15 отсутствует в официальных ожиданиях');
    }
  }
}

const summary = {};
for (const file of manifest.файлы.filter(file => file.роль !== 'свойства')) {
  const input = readVectors(file);
  if (file.вид !== 'нормализация') {
    const vectors = breaks(file.файл, input);
    if (file.вид === 'графемы') verifyBreakWitnesses(vectors);
    summary[file.вид] = {
      случаев: vectors.length,
      'максимум-скаляров': Math.max(...vectors.map(vector => vector.скаляры.length)),
      'максимум-байтов-utf8': Math.max(...vectors.map(vector => byteLengthOfSequence(vector.скаляры))),
      sha256: writeLines(file.вид + '.jsonl', vectors),
    };
    continue;
  }

  const {vectors, sections} = normalization(file.файл, input);
  verifyNormalizationWitnesses(vectors);
  const tested = new Set(vectors.filter(vector => vector.часть === 1).map(vector => vector.столбцы[0][0]));
  if (tested.size !== sections[1]) throw new Error('Повтор представителя Part 1');
  const assignedIntervals = readFileSync(join(directory, 'интервалы-ucd.jsonl'), 'utf8')
    .trimEnd().split('\n').map(line => JSON.parse(line));
  // Assigned = General_Category != Cn. Суррогаты исключены из скалярной области.
  const identity = [];
  let assigned = 0;
  let identities = 0;
  for (const [first, last, , category] of assignedIntervals) {
    if (category === 'Cn' || category === 'Cs') continue;
    for (let point = first; point <= last; ++point) {
      if (!isScalar(point)) throw new Error('В полях UCD получен не скаляр');
      assigned += 1;
      if (tested.delete(point)) continue;
      identities += 1;
      const previous = identity.at(-1);
      if (previous && previous[1] + 1 === point) previous[1] = point;
      else identity.push([point, point]);
    }
  }
  if (tested.size) throw new Error('В Part 1 есть неназначенный скаляр');
  summary[file.вид] = {
    случаев: vectors.length,
    разделы: sections,
    'максимум-скаляров': Math.max(...vectors.map(vector => Math.max(...vector.столбцы.map(part => part.length)))),
    'максимум-байтов-utf8': Math.max(...vectors.map(vector => Math.max(...vector.столбцы.map(byteLengthOfSequence)))),
    'сравнений-по-строкам': vectors.length * 20,
    'назначенных-скаляров': assigned,
    'тождественных-скаляров': identities,
    'тождественных-диапазонов': identity.length,
    'сравнений-на-тождество': identities * 4,
    sha256: writeLines('нормализация.jsonl', vectors),
    'sha256-тождеств': writeLines('тождественные-скаляры.jsonl', identity),
  };
}
process.stdout.write(JSON.stringify(summary, null, 2) + '\n');
