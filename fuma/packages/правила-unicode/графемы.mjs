import {readFileSync} from 'node:fs';
import {gcb, incb} from './классы-графем.mjs';
import {add, and, at, backward, call, chars, choose, coalesce, count, definition, digit, div, eq, equalsAny,
  get, indices, isScalar, lt, map, matchesInterval, mod, nil, no, nonNullArray, not,
  or, prefix, program, refusal, sub, utf8Width, v, valueOf, yes} from './графы-исполнения.mjs';

const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const scalar = v('скаляр');
const sources = v('скаляры');
const size = v('длина');
const i = v('номер');
const properties = v('свойства');
const item = v('знак');
const left = v('левый');
const right = v('правый');
const ri = v('ri-профиль');
const emoji = v('emoji-профиль');
const indic = v('indic-профиль');
const max = 64;
const isControl = value => equalsAny(value, [gcb.CR,gcb.LF,gcb.Control]);
const last = (text, marker, end = i) => coalesce(backward(text, marker, end), -1);

const classify = definition('свойства-графемного-скаляра', {
  скаляр: get('скаляр'),
  страница: at(get('страницы'), digit(div(scalar, 256))),
}, {
  gcb: valueOf('gcb', at(v('страница'), 'GCB'), scalar),
  incb: valueOf('incb', at(v('страница'), 'InCB'), scalar),
  ep: valueOf('ep', at(v('страница'), 'ExtPict'), scalar),
});

const boundary = definition('правило-графемной-границы', {
  номер: get('номер'),
  свойства: get('свойства'),
  'левый': at(at(properties, sub(i, 1)), 'gcb'),
  'правый': at(at(properties, i), 'gcb'),
  'ri-профиль': get('ri'),
  'emoji-профиль': get('emoji'),
  'indic-профиль': get('indic'),
  'последний-не-ri': last(ri, 'b'),
  'число-ri': sub(sub(i, 1), v('последний-не-ri')),
  'последний-ep': last(emoji, 'p', sub(i, 1)),
  'последняя-преграда-ep': last(emoji, 'b', sub(i, 1)),
  'последний-индийский-согласный': last(indic, 'c'),
  'последняя-преграда-incb': last(indic, 'b'),
  'последний-линкер': last(indic, 'l'),
  gb3: and(eq(left, gcb.CR), eq(right, gcb.LF)),
  gb45: or(isControl(left), isControl(right)),
  gb6: and(eq(left, gcb.L), equalsAny(right, [gcb.L,gcb.V,gcb.LV,gcb.LVT])),
  gb7: and(equalsAny(left, [gcb.LV,gcb.V]), equalsAny(right, [gcb.V,gcb.T])),
  gb8: and(equalsAny(left, [gcb.LVT,gcb.T]), eq(right, gcb.T)),
  gb9: equalsAny(right, [gcb.Extend,gcb.ZWJ,gcb.SpacingMark]),
  gb9b: eq(left, gcb.Prepend),
  gb9c: and(eq(at(at(properties, i), 'incb'), incb.Consonant),
    and(lt(v('последняя-преграда-incb'), v('последний-индийский-согласный')),
      lt(v('последний-индийский-согласный'), v('последний-линкер')))),
  gb11: and(eq(left, gcb.ZWJ), and(eq(at(at(properties, i), 'ep'), 1),
    lt(v('последняя-преграда-ep'), v('последний-ep')))),
  gb12: and(and(eq(left, gcb.Regional_Indicator), eq(right, gcb.Regional_Indicator)),
    eq(mod(v('число-ri'), 2), 1)),
  запреты: ['gb6','gb7','gb8','gb9','gb9b','gb9c','gb11','gb12'].map(v).reduce(or),
}, {граница: choose(v('gb3'), no, choose(v('gb45'), yes, not(v('запреты'))))});

const marker = (cases) => chars(properties, 'знак', cases.reduceRight(
  (fallback, [key, value, mark]) => choose(eq(at(item, key), value), mark, fallback), 'b'));
const active = v('действителен');
const keep = v('границы');
const positions = v('номера');
const offsets = v('смещения');
const violation = v('индекс-ошибки');
const valid = v('валидные');
const projection = v('байтовые-границы');
const graph = program('расширенные-графемы-Unicode', [matchesInterval, classify, boundary], {
  скаляры: get('скаляры'),
  длина: count(sources),
  версия: eq(get('версия'), manifest.ucd),
  предел: lt(max, size),
  валидные: map(sources, 'скаляр', choose(isScalar(scalar), 1, 0)),
  префикс: prefix(valid),
  'индекс-ошибки': ['сумма', map(indices(sources), 'номер',
    choose(lt(i, size), choose(eq(at(v('префикс'), add(i, 1)), add(i, 1)), 1, 0), 0))],
  действителен: and(v('версия'), and(not(v('предел')), eq(violation, size))),
  свойства: choose(active, map(sources, 'скаляр',
    call('точка', classify.идентификатор, {скаляр: scalar, страницы: get('страницы')})), ['массив']),
  'ri-профиль': marker([['gcb',gcb.Regional_Indicator,'r']]),
  'emoji-профиль': marker([['ep',1,'p'],['gcb',gcb.Extend,'e']]),
  'indic-профиль': marker([['incb',incb.Consonant,'c'],['incb',incb.Extend,'e'],['incb',incb.Linker,'l']]),
  номера: choose(active, indices(sources), ['массив']),
  смещения: choose(active, prefix(map(sources, 'скаляр', utf8Width(scalar))), ['массив']),
  границы: map(positions, 'номер', choose(or(eq(i, 0), eq(i, size)), i,
    choose(at(call('стык', boundary.идентификатор, {номер:i,свойства:properties,ri,emoji,indic}), 'граница'), i, nil))),
  'байтовые-границы': map(keep, 'граница', choose(eq(v('граница'), nil), nil, at(offsets, v('граница')))),
}, choose(v('версия'), choose(v('предел'), refusal('предел', nil), choose(active, {
  границы:['соединить-массивы', nonNullArray(keep,0,33), nonNullArray(keep,33,32)],
  'границы-utf8':['соединить-массивы', nonNullArray(projection,0,33), nonNullArray(projection,33,32)],
}, refusal('не-скаляр', violation))), refusal('версия-данных',nil)));

process.stdout.write(JSON.stringify(graph) + '\n');
