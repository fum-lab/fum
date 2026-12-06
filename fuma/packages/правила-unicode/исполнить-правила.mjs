import {createHash} from 'node:crypto';
import {spawnSync} from 'node:child_process';
import {readFileSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';

export const profile = JSON.parse(readFileSync(new URL('./контракт.json', import.meta.url), 'utf8'));
export function tables() {
  const raw = readFileSync(new URL('./таблицы.json', import.meta.url));
  const sha = createHash('sha256').update(raw).digest('hex');
  const data = JSON.parse(raw);
  if (data.ucd !== profile.ucd || sha !== '3c14158fd0bf83e5aea17982f5065461f805591cd8f3badd2948ae445595158e') {
    throw new Error('Отпечаток таблиц Unicode');
  }
  return data;
}

export const address = value => String(Math.floor(value / 256));
export function intervalPages(ranges, converters) {
  const pages = new Map();
  for (const [table, convert] of Object.entries(converters)) {
    for (const [lo, hi, value] of ranges[table]) {
      for (let page = Math.floor(lo / 256); page <= Math.floor(hi / 256); ++page) {
        if (!pages.has(page)) pages.set(page, {});
        const item = pages.get(page);
        (item[table] ??= []).push([lo, hi, convert(value)]);
      }
    }
  }
  const empty = Object.fromEntries(Object.keys(converters).map(table => [table, []]));
  return points => Object.fromEntries(points.filter(value =>
    Number.isInteger(value) && value >= 0 && value <= 0x10ffff).map(point =>
    [address(point), {...empty, ...pages.get(Math.floor(point / 256))}]));
}

export function records(file) {
  return readFileSync(file, 'utf8').trimEnd().split('\n').map(line => JSON.parse(line));
}
export function run(runner, scratch, name, inputs) {
  const request = join(scratch, name + '-вход.json');
  const definition = fileURLToPath(new URL(name + '.json', import.meta.url));
  writeFileSync(request, JSON.stringify(inputs.map(input => JSON.stringify(input))));
  const process = spawnSync(runner, ['FUMA', definition, request, '1'], {
    encoding:'utf8', maxBuffer:256 * 1024 * 1024,
  });
  if (process.error) throw process.error;
  if (process.status !== 0) throw new Error(process.stderr);
  const responses = JSON.parse(process.stdout).результаты;
  if (responses.length !== inputs.length) throw new Error(`${name}: длина ответа`);
  return responses.map((response,index) => {
    if (response.ошибка) throw new Error(`${name}, вход ${index + 1}: ${response.ошибка}`);
    return JSON.parse(response.наблюдение.результат.значение);
  });
}
export function verify(label, expected, actual) {
  for (const [index, answer] of expected.entries()) {
    if (JSON.stringify(answer) !== JSON.stringify(actual[index])) {
      throw new Error(`${label}, случай ${index + 1}: ожидалось ${JSON.stringify(answer)}, получено ${JSON.stringify(actual[index])}`);
    }
  }
}
