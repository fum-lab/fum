import {readFileSync} from 'node:fs';
import {join} from 'node:path';
import {intervalPages, profile, records, run, tables, verify} from './исполнить-правила.mjs';

const [runner, scratch, subset] = process.argv.slice(2);
if (!runner || !scratch || (subset && subset !== 'проба')) throw new Error('Нужны интерпретатор и каталог официальных ожиданий');
const data = tables();
const columns = profile.нормализация['индексы-ответов-от-нуля'];
const forms = Object.keys(columns);
const chunk = (rows, size) => Array.from({length:Math.ceil(rows.length/size)}, (_, index) =>
  rows.slice(index*size,(index+1)*size));
const same = (left,right) => JSON.stringify(left) === JSON.stringify(right);

let expanded = new Map();
for (let round=1; round<=18; ++round) {
  const inputs = chunk(data.decomposition, 48).map(batch => ({строки:batch.map(([point, tag, goals]) => ({
    код:point, метка:tag, цели:goals,
    раскрытия:Object.fromEntries(goals.filter(goal=>expanded.has(goal)).map(goal=>[goal,expanded.get(goal)])),
  }))}));
  const responses = run(runner,scratch,'раскрытия',inputs).flat();
  if (responses.length !== data.decomposition.length) throw new Error('Неполная таблица раскрытий');
  const next = new Map(responses.map(record=>[record.код,record.формы]));
  if (next.size !== responses.length) throw new Error('Повтор кода декомпозиции');
  const stable = next.size===expanded.size && [...next].every(([point,value])=>same(value,expanded.get(point)));
  expanded = next;
  if (stable) {
    process.stdout.write(`Декомпозиции достигли неподвижной точки на шаге ${round}.\n`);
    break;
  }
  if (round===18) throw new Error('Не завершено раскрытие декомпозиций');
}

const combining = intervalPages(data.ranges,{CCC:value=>value});
const bySecond = new Map();
for (const [first,second,composite] of data.composition) {
  if (!bySecond.has(second)) bySecond.set(second,[]);
  bySecond.get(second).push([`${first}/${second}`,composite]);
}

function request(input) {
  const direct = input.скаляры;
  const reachable = new Set([0x1100, ...direct]); // Выходная страница алгоритмической декомпозиции хангыль.
  const mappings = {};
  for (const point of direct) {
    if (!expanded.has(point)) continue;
    const entry = expanded.get(point);
    mappings[point] = entry;
    for (const target of entry.flat()) reachable.add(target);
  }
  const pages = Object.fromEntries(Object.entries(combining([...reachable])).map(([key,value])=>[key,value.CCC]));
  const pairs = Object.fromEntries([...reachable].flatMap(point=>bySecond.get(point) ?? []));
  return {...input, раскрытия:mappings, ccc:pages, пары:pairs};
}

const testCases = [...profile.свидетели,...profile.отказы].filter(test=>test.оператор==='нормализация');
testCases.push(
  {вход:{версия:profile.ucd,форма:'NFD',скаляры:[65,769,807]},ожидание:{скаляры:[65,807,769]}},
  {вход:{версия:profile.ucd,форма:'NFC',скаляры:[65,773,778]},ожидание:{скаляры:[65,773,778]}},
  {вход:{версия:profile.ucd,форма:'NFC',скаляры:[44032,4520]},ожидание:{скаляры:[44033]}},
  {вход:{версия:profile.ucd,форма:'NFD',скаляры:Array(22).fill(44033)},ожидание:{отказ:'предел',индекс:null}},
  {вход:{версия:profile.ucd,форма:'NFC',скаляры:[]},ожидание:{скаляры:[]}},
);
const projected = value => value.отказ ? {отказ:value.отказ,индекс:value.индекс} : {скаляры:value.скаляры};
verify('Пробы UAX #15',testCases.map(test=>test.ожидание),
  run(runner,scratch,'формы-нормализации',testCases.map(test=>request(test.вход))).map(projected));

const all = records(join(scratch,'нормализация.jsonl'));
const official = subset ? all.filter(vector=>vector.часть!==1).slice(0,100) : all;
const inputs = new Map();
for (const vector of official) for (const sequence of vector.столбцы) inputs.set(JSON.stringify(sequence),sequence);
const results = new Map();
for (const batch of chunk([...inputs.values()], 1024)) {
  const answers = run(runner,scratch,'формы-нормализации',batch.map(скаляры =>
    request({версия:profile.ucd,форма:'все',скаляры})));
  for (const [index,response] of answers.entries()) results.set(JSON.stringify(batch[index]),response);
}
let assertions = 0;
for (const vector of official) {
  for (const [index,sequence] of vector.столбцы.entries()) {
    const actual = results.get(JSON.stringify(sequence));
    for (const form of forms) {
      const expected = vector.столбцы[columns[form][index]];
      if (!same(actual[form],expected)) {
        throw new Error(`NormalizationTest.txt:${vector.источник.строка} c${index+1} ${form}: ${JSON.stringify(sequence)} → ${JSON.stringify(actual)} вместо ${JSON.stringify(expected)}`);
      }
      assertions += 1;
    }
  }
}

const intervals = records(join(scratch,'тождественные-скаляры.jsonl'));
const points = data.decomposition.map(row => row[0]);
function lowerBound(sorted,point) {
  let lo=0, hi=sorted.length;
  while (lo<hi) {
    const mid=Math.floor((lo+hi)/2);
    if (sorted[mid]<point) lo=mid+1;
    else hi=mid;
  }
  return sorted[lo] ?? null;
}
const requested = intervals.map(([lo,hi])=>[lo,hi,lowerBound(points,lo)]);
const identityResults = run(runner,scratch,'тождества',chunk(requested,256).map(диапазоны=>({диапазоны})));
const proven = identityResults.reduce((total,row)=>total+row.скаляров,0);
const measures = JSON.parse(readFileSync(join(scratch,'ожидания.json'),'utf8')).нормализация;
if (proven !== measures['тождественных-скаляров'] || forms.length*proven !== measures['сравнений-на-тождество']) {
  throw new Error('Не доказано тождество для всех назначенных скаляров вне Part 1');
}
if (!subset && assertions!==measures['сравнений-по-строкам']) throw new Error('Неполный корпус UAX #15');
process.stdout.write(`UAX #15: ${official.length} строк, ${assertions} сравнений, ${inputs.size} уникальных последовательностей, ${testCases.length} проб и тождество ${proven} скаляров в четырёх формах.\n`);
