import {join} from 'node:path';
import {gcb, incb} from './классы-графем.mjs';
import {intervalPages, profile, records, run, tables, verify} from './исполнить-правила.mjs';

const [runner, scratch] = process.argv.slice(2);
if (!runner || !scratch) throw new Error('Нужны интерпретатор и каталог официальных ожиданий');
const pages = intervalPages(tables().ranges, {GCB: value => gcb[value], InCB: value => incb[value], ExtPict: value => value});
const official = records(join(scratch, 'графемы.jsonl'));
const probes = [...profile.свидетели, ...profile.отказы].filter(probe => probe.оператор === 'графемы');
const bounds = [
  {вход:{версия:profile.ucd, скаляры:Array(64).fill(65)},
    ожидание:{границы:Array.from({length:65},(_, index)=>index),
      'границы-utf8':Array.from({length:65},(_, index)=>index)}},
  {вход:{версия:profile.ucd, скаляры:Array(65).fill(65)},
    ожидание:{отказ:'предел', индекс:null}},
];
const cases = official.map(vector => ({
  вход:{версия: profile.ucd, скаляры: vector.скаляры},
  ожидание:{границы: vector.границы, 'границы-utf8': vector['границы-utf8']},
})).concat(probes, bounds);
const inputs = cases.map(test => ({...test.вход, страницы:pages(test.вход.скаляры)}));
const responses = run(runner, scratch, 'графемы', inputs).map(response =>
  response.отказ ? {отказ:response.отказ, индекс:response.индекс} :
    {границы:response.границы, 'границы-utf8':response['границы-utf8']});
verify('UAX #29', cases.map(test => test.ожидание), responses);
process.stdout.write(`Проверены ${official.length} официальных графемных векторов и ${probes.length + bounds.length} проб контракта и границ профиля.\n`);
