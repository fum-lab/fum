// Хостовый транспорт. Разрезает поля и сортирует числовые ключи.
// Семантику выбора, декодирование, композицию и свёртку задают графы FUMA.
import {spawnSync} from 'node:child_process';
import {readFileSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';

const [runner, directory, profile = 'все'] = process.argv.slice(2);
if (!runner || !directory || !['все', 'графемы', 'нормализация'].includes(profile)) {
  throw new Error('Нужны интерпретатор, каталог проверенных данных и допустимый профиль');
}
const graphemes = profile !== 'нормализация';
const normalization = profile !== 'графемы';
const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const bytes = text => Array.from(text, character => character.codePointAt(0));
const lexeme = text => ({текст: text, байты: bytes(text)});
const numericOrder = (left, right) => left[0] - right[0] || left[1] - right[1];
const lines = file => readFileSync(join(directory, file), 'utf8').trimEnd().split('\n');
const batch = (rows, extra = {}) => Array.from({length: Math.ceil(rows.length / 48)}, (_, index) => ({
  ...extra, строки: rows.slice(index * 48, (index + 1) * 48),
}));
function run(name, inputs, expectedError) {
  const definition = fileURLToPath(new URL(name + '.json', import.meta.url));
  const request = join(directory, 'таблицы-вход.json');
  writeFileSync(request, JSON.stringify(inputs.map(input => JSON.stringify(input))));
  const execution = spawnSync(runner, ['FUMA', definition, request, '1'], {
    encoding: 'utf8', maxBuffer: 128 * 1024 * 1024,
  });
  if (execution.error) throw execution.error;
  if (execution.status !== 0) throw new Error(execution.stderr);
  const responses = JSON.parse(execution.stdout).результаты;
  if (responses.length !== inputs.length) throw new Error(`${name}: длина ответа`);
  if (expectedError) {
    if (responses.length !== 1 || responses[0].ошибка !== expectedError) {
      throw new Error(`${name}: ожидался отказ ${expectedError}`);
    }
    return [];
  }
  return responses.map((response, index) => {
    if (response.ошибка) throw new Error(`${name}, порция ${index + 1}: ${response.ошибка}`);
    return JSON.parse(response.наблюдение.результат.значение);
  });
}

function propertyRow(line) {
  const [hexRange, name, value = ''] = line.split(';').map(field => field.trim());
  const [first, last = first] = hexRange.split('..');
  if (name === undefined) throw new Error('Не хватает полей свойства UCD');
  return {границы: [bytes(first), bytes(last)], имя: name, значение: value};
}
function unicodeRow(line) {
  const fields = line.split(';');
  if (fields.length !== 15) throw new Error('Не хватает полей UnicodeData');
  return {
    код: bytes(fields[0]), класс: bytes(fields[3]),
    лексемы: fields[5] ? fields[5].split(/\s+/).map(lexeme) : [],
  };
}

const namedSources = [
  ...(graphemes ? [
    ['GCB','auxiliary/GraphemeBreakProperty.txt'],
    ['InCB','DerivedCoreProperties.txt'],
    ['ExtPict','emoji/emoji-data.txt'],
  ] : []),
  ...(normalization ? [['FCE','DerivedNormalizationProps.txt']] : []),
];
const propertyRequests = namedSources.flatMap(([kind, file]) => {
  const rows = lines(file).map(line => line.split('#', 1)[0].trim()).filter(Boolean).map(propertyRow);
  return batch(rows, {вид:kind});
});
const ranges = Object.fromEntries(namedSources.map(([key]) => [key, []]));
if (normalization) ranges.CCC = [];
for (const [index, records] of run('свойства', propertyRequests).entries()) {
  const kind = propertyRequests[index].вид;
  ranges[kind].push(...records.filter(record => record !== null));
}
const names = Object.keys(ranges);
const [badOverlap] = run('свёртка', [{интервалы:[[1,3,'A'],[3,4,'B']]}]);
if (badOverlap.отказ !== 'пересечение-интервалов') throw new Error('Не отказано пересечение интервалов');
if (graphemes) {
  run('свойства', [{вид:'GCB', строки:[propertyRow('0301..0300; Extend')]}], 'диапазон-JSON');
}
const decomposition = [];
const composition = [];
if (normalization) {
  run('нормализация', [{
    исключения: [],
    строки:[{код:bytes('0041'), класс:bytes('0'), лексемы:[lexeme('<неподдерживаемая>'),lexeme('0041')]}],
  }], 'диапазон-JSON');
  const input = lines('UnicodeData.txt').map(unicodeRow);
  for (const records of run('нормализация', batch(input, {исключения: ranges.FCE}))) {
    for (const record of records) {
      if (record.класс !== null) ranges.CCC.push(record.класс);
      if (record.декомпозиция !== null) decomposition.push(record.декомпозиция);
      if (record.композиция !== null) composition.push(record.композиция);
    }
  }
}
const requests = names.map(name => ({интервалы: ranges[name].sort(numericOrder)}));
for (const [index, result] of run('свёртка', requests).entries()) {
  if (result.отказ) throw new Error(`${names[index]}: ${result.отказ}`);
  ranges[names[index]] = result.интервалы.filter(interval => interval !== null);
}
composition.sort(numericOrder);
for (let index = 1; index < composition.length; ++index) {
  if (numericOrder(composition[index - 1], composition[index]) === 0) throw new Error('Повтор пары композиции');
}
process.stdout.write(JSON.stringify({
  schema:'fum.unicode.tables.1', ucd:manifest.ucd, ranges, decomposition, composition,
}) + '\n');
