import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
import {profile} from './исполнить-правила.mjs';

const [mode, fixturePath, observedPath] = process.argv.slice(2);
if (!fixturePath || (mode === '--сверить' ? !observedPath : mode !== '--входы' || observedPath)) {
  throw new Error('Нужны --входы <эталон> или --сверить <эталон> <наблюдения>');
}
const read = file => JSON.parse(readFileSync(file, 'utf8'));
const {unicode, векторы} = read(fixturePath);
assert.equal(unicode, profile.ucd);
assert.equal(векторы.length, 8);
assert.equal(new Set(векторы.map(row => row.имя)).size, векторы.length);
const forms = Object.keys(profile.нормализация['индексы-ответов-от-нуля']);
const cases = векторы.flatMap(({имя, блоки, ожидание}) => forms.map(форма => ({
  имя, форма, версия:unicode, блоки, ожидаемые:ожидание[форма],
})));
if (mode === '--входы') {
  console.log(JSON.stringify(cases.map(({ожидаемые, ...request}) => request), null, 2));
} else {
  const observations = read(observedPath);
  assert(Array.isArray(observations));
  assert.equal(observations.length, cases.length);
  const responses = new Map(observations.map(row => [JSON.stringify([row.имя, row.форма]), row.части]));
  assert.equal(responses.size, cases.length, 'Повтор адреса наблюдения');
  const failures = [];
  for (const {имя, форма, блоки, ожидаемые} of cases) {
    const address = `${имя}/${форма}`;
    const parts = responses.get(JSON.stringify([имя, форма]));
    assert(Array.isArray(parts), `${address}: наблюдение отсутствует`);
    assert.equal(parts.length, блоки.length + 1, `${address}: нужен выход каждого блока и отдельного завершения`);
    assert(parts.every(Array.isArray), `${address}: выход части должен быть массивом скаляров`);
    const actual = parts.flat();
    if (actual.length !== ожидаемые.length || actual.some((value, i) => value !== ожидаемые[i])) {
      const first = ожидаемые.findIndex((value, i) => value !== actual[i]);
      const index = first < 0 ? ожидаемые.length : first;
      const codePoint = value => Number.isInteger(value) ? `U+${value.toString(16).toUpperCase()}` : 'конец';
      failures.push(`${address}, скаляр ${index}: ${codePoint(actual[index])} вместо ${codePoint(ожидаемые[index])} ` +
        `(длины ${actual.length} и ${ожидаемые.length})`);
    }
  }
  assert.equal(failures.length, 0, failures.join('\n'));
  console.log(`Проверены ${cases.length} пар вход/форма (${unicode}).`);
}
