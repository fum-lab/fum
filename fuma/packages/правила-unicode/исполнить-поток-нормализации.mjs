import assert from 'node:assert/strict';
import {readFileSync, writeFileSync} from 'node:fs';
import {join} from 'node:path';
import {profile, records, run} from './исполнить-правила.mjs';
import {chunk, normalizationInputs} from './вход-нормализации.mjs';

const [runner, scratch, vectorsPath, subset] = process.argv.slice(2);
assert(runner && scratch && vectorsPath && (!subset || subset === 'адресно'));
const {request, expanded} = normalizationInputs(runner, scratch);
assert(Math.max(3, ...[...expanded.values()].map(([canonical]) => canonical.length)) <= 4);
assert(Math.max(...[...expanded.values()].map(([,compatible]) => compatible.length)) <= 18);

const graph = 'поток-нормализации';
function decode(text) {
  assert.match(text, /^(?:[0-9]{1,7},)*$/);
  return text === '' ? [] : text.slice(0,-1).split(',').map(Number);
}

function execute(cases) {
  const streams = cases.map(({версия, форма, блоки}) => ({
    data:{версия,форма}, blocks:блоки, position:0, state:null, output:[],
  }));
  const steps = 1+Math.max(...streams.map(stream => stream.blocks.length));
  for (let step=0; step<steps; ++step) {
    const active = streams.filter(stream => step <= stream.blocks.length);
    const answers = run(runner,scratch,graph,active.map(({data,blocks,state}) =>
      request({...data, состояние:state, скаляры:blocks[step] ?? [], конец:step === blocks.length},
        state?.знаки.map(([,point]) => point))));
    for (const [i, response] of answers.entries()) {
      const current = active[i];
      assert(response.состояние, JSON.stringify(response));
      current.position += current.blocks[step]?.length ?? 0;
      assert.equal(response.состояние.принято,current.position);
      assert.equal(response.состояние.завершён,step === current.blocks.length);
      current.state = response.состояние;
      current.output.push(decode(response.выход));
    }
  }
  return streams.map(stream => stream.output);
}

const vectors = JSON.parse(readFileSync(vectorsPath,'utf8'));
const outputs = execute(vectors);
writeFileSync(join(scratch,'наблюдения-нормализации.json'), JSON.stringify(vectors.map(({имя,форма},index) => ({
  имя, форма, части:outputs[index],
}))));

const simple = {версия:profile.ucd, форма:'NFC', скаляры:[], конец:false, состояние:null};
const runProbes = entries => run(runner,scratch,graph,entries.map(entry => request({...simple,...entry})));
const [open, closed] = runProbes([{скаляры:[65]}, {конец:true}]);
const probes = runProbes([
  {состояние:open.состояние},
  {состояние:open.состояние, скаляры:[0x301,0xd800]},
  {состояние:open.состояние, форма:'NFD'},
  {состояние:closed.состояние},
  {скаляры:Array(65).fill(65)}, {версия:'16.0.0'}, {форма:'NFCX'}, {конец:0},
]);
assert.equal(open.выход,'');
assert.equal(closed.выход,'');
assert.deepEqual(probes[0],open);
assert.deepEqual(probes.slice(1),[
  {отказ:'не-скаляр',индекс:2}, {отказ:'профиль-состояния',индекс:null},
  {отказ:'конец-потока',индекс:null}, {отказ:'предел',индекс:null},
  {отказ:'версия-данных',индекс:null}, {отказ:'форма-нормализации',индекс:null},
  {отказ:'флаг-конца',индекс:null},
]);
if (!subset) {
  const official = records(join(scratch,'нормализация.jsonl'));
  const columns = profile.нормализация['индексы-ответов-от-нуля'];
  const unique = new Map();
  for (const row of official) {
    for (const [index, sequence] of row.столбцы.entries()) {
      const key = JSON.stringify(sequence);
      const address = `NormalizationTest.txt:${row.источник.строка} c${index+1}`;
      const expected = Object.fromEntries(Object.entries(columns).map(([form, mapping]) => [form,row.столбцы[mapping[index]]]));
      const previous = unique.get(key);
      if (previous) {
        assert.deepEqual(previous.expected,expected,address);
        ++previous.occurrences;
      } else {
        unique.set(key,{sequence,expected,address,occurrences:1});
      }
    }
  }
  let evaluated = 0;
  let comparisons = 0;
  for (const batch of chunk([...unique.values()],256)) {
    const cases = batch.flatMap(({sequence,expected,address,occurrences}) => {
      const cut = Math.max(1,Math.floor(sequence.length/2));
      const blocks = sequence.length < 2 ? [sequence] : [sequence.slice(0,cut),sequence.slice(cut)];
      return Object.entries(expected).map(([форма,expect]) => ({
        версия:profile.ucd, форма, блоки:blocks, expect, address, occurrences,
      }));
    });
    const output = execute(cases);
    for (const [i,test] of cases.entries()) {
      assert.deepEqual(output[i].flat(),test.expect,`${test.address}/${test.форма}`);
      comparisons += test.occurrences;
      ++evaluated;
    }
    if (evaluated % 8192 === 0) console.log(`UAX #15: вычислено ${evaluated} пар вход/форма, сверено ${comparisons} ожиданий.`);
  }
  const metrics = JSON.parse(readFileSync(join(scratch,'ожидания.json'),'utf8')).нормализация;
  assert.equal(comparisons,metrics['сравнений-по-строкам']);
  console.log(`UAX #15: ${official.length} официальных строк, ${unique.size} уникальных входов, ${comparisons} сравнений.`);
}
console.log(`Исполнены ${vectors.length} адресных потоков и 9 проверок контракта.`);
