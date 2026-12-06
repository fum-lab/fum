import assert from 'node:assert/strict';
import {readFileSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {gcb, incb} from './классы-графем.mjs';
import {intervalPages, profile, records, run, tables} from './исполнить-правила.mjs';

const [runner, scratch, vectorsPath, officialPath] = process.argv.slice(2);
const pages = intervalPages(tables().ranges, {
  GCB: value => gcb[value], InCB: value => incb[value], ExtPict: value => value,
});
const graph = 'поток-графем';
const input = (скаляры, состояние, конец, версия = profile.ucd) => ({
  скаляры, состояние, конец, версия, страницы:pages(скаляры),
});
const vectors = JSON.parse(readFileSync(vectorsPath, 'utf8'));
const cases = vectors.map(({идентификатор, разбиение, блоки, ожидание}) => ({
  идентификатор, разбиение, блоки, ожидание,
}));
for (const [index, row] of records(officialPath).entries()) {
  const {скаляры, границы, 'границы-utf8': bytes} = row;
  cases.push({идентификатор:`UAX29/${index + 1}`, разбиение:'по-одному',
    блоки:скаляры.map(value => [value]), ожидание:{границы, 'границы-utf8':bytes}});
}
const states = cases.map(() => ({state:null, границы:[], 'границы-utf8':[]}));
for (let index = 0; index < Math.max(...cases.map(row => row.блоки.length)); ++index) {
  const active = cases.flatMap(({блоки}, caseIndex) => index < блоки.length ?
    [{caseIndex, request:input(блоки[index], states[caseIndex].state, index + 1 === блоки.length)}] : []);
  const responses = run(runner, scratch, graph, active.map(({request}) => request));
  for (const [i, {caseIndex}] of active.entries()) {
    const {состояние, границы, 'границы-utf8': bytes} = responses[i];
    assert(состояние, JSON.stringify(responses[i]));
    states[caseIndex].state = состояние;
    states[caseIndex].границы.push(...границы);
    states[caseIndex]['границы-utf8'].push(...bytes);
  }
}
const observations = cases.map(({идентификатор, разбиение, ожидание}, index) => {
  const {границы, 'границы-utf8': bytes} = states[index];
  const result = {границы, 'границы-utf8':bytes};
  assert.deepEqual(result, ожидание, `${идентификатор}/${разбиение}`);
  return {идентификатор, разбиение, ...result};
});
const probe = requests => run(runner, scratch, graph, requests);
const [pending, empty, wrong, over, invalid, foreign, flag, dense] = probe([
  input([0x1f469, 0x308], null, false), input([], null, true), input([], null, false, '16.0.0'),
  input(Array(65).fill(0x61), null, false), input([0x61, 0xd800], null, true),
  input([], {профиль:'другой-профиль'}, false), input([], null, 0),
  input(Array(64).fill(0x61), null, true),
]);
const [idle, end, closed, absolute] = probe([
  input([], pending.состояние, false), input([], pending.состояние, true),
  input([], empty.состояние, true), input([0x61, 0xd800], pending.состояние, false),
]);
function boundaries(output) {
  return [output.границы, output['границы-utf8']];
}
const densePositions = Array.from({length:65}, (_, index) => index);
assert.deepEqual([
  boundaries(pending), boundaries(empty), boundaries(idle), boundaries(end), idle.состояние,
  wrong, over, invalid, foreign, closed, absolute, flag, boundaries(dense),
  pending.состояние['начало-графемы'], end.состояние['начало-графемы'],
], [
  [[0],[0]], [[0],[0]], [[],[]], [[2],[6]], pending.состояние,
  {отказ:'версия-данных', индекс:null}, {отказ:'предел', индекс:null},
  {отказ:'не-скаляр', индекс:1}, {отказ:'профиль-состояния', индекс:null},
  {отказ:'конец-потока', индекс:null}, {отказ:'не-скаляр', индекс:3},
  {отказ:'флаг-конца', индекс:null}, [densePositions,densePositions], [0,0], null,
], 'Контракт потока');
writeFileSync(join(scratch, 'наблюдения-потока.json'), JSON.stringify(observations.slice(0, vectors.length)));
console.log(`Проверены ${cases.length - vectors.length} официальных векторов, ${vectors.length} длинных разбиений и 15 проверок контракта потока.`);
