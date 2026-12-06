import {readFileSync} from 'node:fs';
import {gcb, incb} from './классы-графем.mjs';
import {classify, localRules} from './правила-границ-графем.mjs';
import {add, and, array, at, call, choose, count, definition, eq, get, indices, isScalar,
  lt, map, matchesInterval, nil, no, not, or, prefix, program, refusal, sum, utf8Width, v, yes}
  from './графы-исполнения.mjs';

const {ucd} = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const profile = `uax29-r47/${ucd}/поток-1`;
const maxBlock = 64;
const groupSize = 8;
const concat = (left, right) => ['соединить-массивы', left, right];
const state = v('состояние');
const start = {
  профиль:profile, скаляры:0, байты:0, 'начало-графемы':nil, gcb:-1,
  'ri-нечётно':no, 'ep-extend':no, 'ep-zwj':no, incb:0, завершён:no,
};
const stepInput = v('порция');
const scalar = v('скаляр');
const properties = v('свойства');
const left = at(state, 'gcb');
const right = at(properties, 'gcb');
const indic = at(properties, 'incb');
const ep = eq(at(properties, 'ep'), 1);
const ri = eq(right, gcb.Regional_Indicator);
const isStart = eq(at(state, 'скаляры'), 0);
const here = array(at(state, 'скаляры'), at(state, 'байты'));
const oldIndic = at(state, 'incb');
const border = v('граница');
const bounds = at(stepInput, 'границы');

const step = definition('шаг-потока-графем', {
  порция:get('порция'),
  состояние:at(stepInput, 'состояние'),
  скаляр:get('скаляр'),
  свойства:call('классы', classify.идентификатор, {скаляр:scalar, страницы:get('страницы')}),
  ...localRules(left, right),
  gb9c:and(eq(indic, incb.Consonant), eq(oldIndic, 2)),
  gb11:and(ep, at(state, 'ep-zwj')),
  gb12:and(ri, at(state, 'ri-нечётно')),
  запреты:['gb6','gb7','gb8','gb9','gb9b','gb9c','gb11','gb12'].map(v).reduce(or),
  граница:or(isStart, choose(v('gb3'), no, choose(v('gb45'), yes, not(v('запреты'))))),
}, {
  состояние:{
    профиль:profile,
    скаляры:add(at(state, 'скаляры'), 1),
    байты:add(at(state, 'байты'), utf8Width(scalar)),
    'начало-графемы':choose(border, here, at(state, 'начало-графемы')),
    gcb:right,
    'ri-нечётно':and(ri, not(at(state, 'ri-нечётно'))),
    'ep-extend':or(ep, and(eq(right, gcb.Extend), at(state, 'ep-extend'))),
    'ep-zwj':and(eq(right, gcb.ZWJ), at(state, 'ep-extend')),
    incb:choose(eq(indic, incb.Consonant), 1,
      choose(eq(indic, incb.Extend), oldIndic, choose(and(eq(indic, incb.Linker), lt(0, oldIndic)), 2, 0))),
    завершён:no,
  },
  границы:choose(border, concat(bounds, array(here)), bounds),
});

const scalars = v('скаляры');
const size = v('длина');
const steps = {};
for (let offset = 0; offset < groupSize; ++offset) {
  const index = add(get('начало'), offset);
  const previous = offset === 0 ? get('порция') : v(`шаг-${offset - 1}`);
  steps[`шаг-${offset}`] = choose(lt(index, size), call(`скаляр-${offset}`, step.идентификатор, {
    скаляр:at(scalars, index), страницы:get('страницы'), порция:previous,
  }), previous);
}
const group = definition('группа-потока-графем', {
  скаляры:get('скаляры'), длина:count(scalars), ...steps,
}, v(`шаг-${groupSize - 1}`));

const groups = {};
const groupCount = maxBlock / groupSize;
for (let index = 0; index < groupCount; ++index) {
  const startIndex = index * groupSize;
  const previous = index === 0 ? {состояние:state, границы:array()} : v(`группа-${index - 1}`);
  groups[`группа-${index}`] = choose(and(v('действителен'), lt(startIndex, size)),
    call(`группа-${index}`, group.идентификатор, {
      скаляры:scalars, страницы:get('страницы'), начало:startIndex, порция:previous,
    }), previous);
}

const result = v(`группа-${groupCount - 1}`);
const next = at(result, 'состояние');
const eof = v('конец');
const positions = v('позиции');
const point = v('точка');
const index = v('номер');
const graph = program('поток-расширенных-графем-Unicode', [matchesInterval, classify, step, group], {
  скаляры:get('скаляры'),
  длина:count(scalars),
  состояние:choose(eq(get('состояние'), nil), start, get('состояние')),
  конец:get('конец'),
  версия:eq(get('версия'), ucd),
  профиль:eq(at(state, 'профиль'), profile),
  открыт:and(v('профиль'), eq(at(state, 'завершён'), no)),
  предел:lt(maxBlock, size),
  'флаг-конца':or(eq(eof, yes), eq(eof, no)),
  префикс:prefix(map(scalars, 'точка', choose(isScalar(point), 1, 0))),
  'индекс-ошибки':sum(map(indices(scalars), 'номер',
    choose(lt(index, size), choose(eq(at(v('префикс'), add(index, 1)), add(index, 1)), 1, 0), 0))),
  действителен:and(v('версия'), and(v('открыт'), and(v('флаг-конца'),
    and(not(v('предел')), eq(v('индекс-ошибки'), size))))),

  ...groups,

  позиции:choose(and(v('действителен'), eq(eof, yes)),
    concat(at(result, 'границы'), array(array(at(next, 'скаляры'), at(next, 'байты')))),
    at(result, 'границы')),
}, choose(v('действителен'), {
  состояние:{
    профиль:profile,
    скаляры:at(next, 'скаляры'), байты:at(next, 'байты'),
    'начало-графемы':choose(eof, nil, at(next, 'начало-графемы')),
    gcb:at(next, 'gcb'), 'ri-нечётно':at(next, 'ri-нечётно'),
    'ep-extend':at(next, 'ep-extend'), 'ep-zwj':at(next, 'ep-zwj'), incb:at(next, 'incb'),
    завершён:eof,
  },
  границы:map(positions, 'точка', at(point, 0)),
  'границы-utf8':map(positions, 'точка', at(point, 1)),
}, choose(not(v('версия')), refusal('версия-данных', nil),
  choose(not(v('профиль')), refusal('профиль-состояния', nil),
    choose(not(v('открыт')), refusal('конец-потока', nil),
      choose(not(v('флаг-конца')), refusal('флаг-конца', nil),
        choose(v('предел'), refusal('предел', nil),
          refusal('не-скаляр', add(at(state, 'скаляры'), v('индекс-ошибки'))))))))));

process.stdout.write(JSON.stringify(graph) + '\n');
