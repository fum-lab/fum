import {fileURLToPath} from 'node:url';
import {profile} from './исполнить-правила.mjs';
import {classOf, expandPoint, hangul, pair} from './графы-нормализации.mjs';
import {add, and, array, at, call, cat, choose, count, definition, digit, eq, equalsAny, get,
  indices, isScalar, lt, map, matchesInterval, nil, no, not, optional, or, prefix, present, program,
  refusal, sub, sum, v, yes} from './графы-исполнения.mjs';

const version = `uax15-r57/${profile.ucd}/поток-1`;
const forms = ['NFC','NFD','NFKC','NFKD'];
const starter = v('основа');
const marks = v('знаки');
const point = v('скаляр');
const cls = v('класс');
const index = v('номер');
const size = v('длина');
const state = v('состояние');
const record = v('знак');
const next = v('следующий');
const concat = (left, right) => ['соединить-массивы', left, right];
const composite = (name, left, right) => at(call(name, pair.идентификатор,
  {левый:left, правый:right, пары:get('пары')}), 'результат');

// Среди упорядоченных знаков непоглощённый знак блокирует следующие знаки своего CCC.
// Знак сразу после последнего успеха имеет класс выше всех предшествующих непоглощённых.
const candidates = v('кандидаты');
const removed = v('поглощены');
const cursor = v('последний-успех');
const first = v('первый');
const attempt = definition('поглотить-следующий-знак-UCD', {
  знаки:get('знаки'),
  основа:get('основа'),
  поглощены:get('поглощены'),
  'последний-успех':get('последний-успех'),
  длина:count(marks),
  кандидаты:map(indices(marks), 'номер', choose(and(lt(cursor, index), lt(index, size)),
    choose(or(eq(index, add(cursor, 1)), not(eq(at(marks, sub(index,1), 0), at(marks, index, 0)))),
      composite('пара-знака', starter, at(marks, index, 1)), nil), nil)),
  префикс:prefix(map(candidates, 'знак', choose(present(record), 1, 0))),
  первый:sum(map(indices(marks), 'номер',
    choose(and(lt(index, size), eq(at(v('префикс'), add(index, 1)), 0)), 1, 0))),
}, choose(lt(first, size), {
  основа:at(candidates, first), поглощены:concat(removed, array(first)), 'последний-успех':first,
}, {основа:starter, поглощены:removed, 'последний-успех':size}));

// Каждый поглощённый скаляр удлиняет каноническое раскрытие основы на единицу.
const maxCanonical = 4;
const passes = {};
for (let i=0; i<maxCanonical-1; ++i) {
  const prior = i === 0 ? {основа:starter, поглощены:array(), 'последний-успех':-1} : v(`проход-${i-1}`);
  passes[`проход-${i}`] = call(`поглощение-${i}`, attempt.идентификатор, {
    знаки:marks, пары:get('пары'), основа:at(prior,'основа'), поглощены:at(prior,'поглощены'),
    'последний-успех':at(prior,'последний-успех'),
  });
}
const lastPass = v(`проход-${maxCanonical-2}`);
const composeMarks = definition('закрыть-каноническую-последовательность-UCD', {
  основа:get('основа'),
  знаки:get('знаки'),
  'можно-компоновать':and(get('композиция'), and(present(starter), lt(0,count(marks)))),
  итог:choose(v('можно-компоновать'), call('проходы','скомпоновать-знаки-UCD',
    {основа:starter, знаки:marks, пары:get('пары')}), {основа:starter, поглощены:array()}),
  длина:count(marks),
  поглощены:at(v('итог'),'поглощены'),
  'основа-итога':at(v('итог'),'основа'),
}, {
  основа:v('основа-итога'),
  'есть-знаки':lt(count(removed), size),
  // Пропуск поглощённых знаков выполнен при сборке десятичного выхода внутри графа.
  текст:cat(choose(present(v('основа-итога')), cat(digit(v('основа-итога')), ','), ''),
    ['соединить-строки', '', map(indices(marks),'номер',
      choose(and(lt(index,size), eq(sum(map(removed,'поглощён',
        choose(eq(index,v('поглощён')),1,0))),0)), cat(digit(at(marks,index,1)),','), ''))]),
});
const composePasses = definition('скомпоновать-знаки-UCD', {
  основа:get('основа'), знаки:get('знаки'), ...passes,
}, lastPass);

const item = v('вставляемый');
const insertAt = v('место');
const insert = definition('вставить-знак-в-каноническом-порядке', {
  знаки:get('знаки'), вставляемый:get('элемент'),
  класс:at(item,0),
  место:sum(map(marks,'знак',choose(lt(cls,at(record,0)),0,1))),
}, {знаки:map(indices(marks),'номер',choose(eq(index,insertAt),item,
  at(marks,choose(lt(index,insertAt),index,sub(index,1)))))});

const step = definition('шаг-потока-нормализации-UCD', {
  состояние:get('состояние'),
  скаляр:get('скаляр'),
  основа:at(state,'основа'),
  знаки:at(state,'знаки'),
  класс:at(call('класс', classOf.идентификатор,{скаляр:point, страницы:get('ccc')}),'класс'),
  'новая-основа':eq(cls,0),
  закрытая:choose(v('новая-основа'), call('закрыть',composeMarks.идентификатор,
    {основа:starter, знаки:marks, пары:get('пары'), композиция:get('композиция')}), nil),
  следующий:choose(and(v('новая-основа'),get('композиция')),
    choose(and(present(at(v('закрытая'),'основа')), not(at(v('закрытая'),'есть-знаки'))),
      composite('пара-основ',at(v('закрытая'),'основа'),point), nil), nil),
}, choose(v('новая-основа'), {
  основа:choose(present(next),next,point), знаки:array(),
  выход:choose(present(next),at(state,'выход'),cat(at(state,'выход'),at(v('закрытая'),'текст'))),
}, {
  основа:starter,
  знаки:at(call('добавить-знак',insert.идентификатор,{знаки:marks,элемент:array(cls,point)}),'знаки'),
  выход:at(state,'выход'),
}));

const sequence = v('скаляры');
const inputs = get('скаляры');
const config = {ccc:get('ccc'), пары:get('пары'), композиция:get('композиция')};
const decomposition = definition('шаг-исходного-скаляра-UCD', {
  скаляры:at(call('раскрыть',expandPoint.идентификатор,{
    скаляр:get('скаляр'), совместимая:get('совместимая'), раскрытия:get('раскрытия'),
  }),'скаляры'),
  длина:count(sequence),
  ...chain(18, 'атом', get('состояние'), (i, prior) => choose(lt(i,size),
    call(`атом-${i}`,step.идентификатор,{...config,скаляр:at(sequence,i),состояние:prior}), prior)),
}, v('атом-17'));

function chain(length, name, initial, apply) {
  return Object.fromEntries(Array.from({length}, (_,i) => [
    `${name}-${i}`,apply(i,i === 0 ? initial : v(`${name}-${i-1}`)),
  ]));
}
const groupSize = 8;
const chunk = definition('группа-потока-нормализации-UCD', {
  длина:count(inputs),
  ...chain(groupSize, 'переход',get('состояние'), (i, prior) => {
    const position = add(get('сдвиг'),i);
    return choose(lt(position,size), call(`переход-${i}`,decomposition.идентификатор,{
      ...config, скаляр:at(inputs,position), состояние:prior,
      совместимая:get('совместимая'), раскрытия:get('раскрытия'),
    }), prior);
  }),
}, v('переход-7'));

const empty = {профиль:version, форма:get('форма'), принято:0, завершён:no, основа:nil, знаки:array()};
const cursorState = v('поток');
const normalForm = v('форма');
const end = v('конец');
const valid = v('действителен');
const groups = 64/groupSize;
const result = v(`группа-${groups-1}`);
const firstInvalid = v('первый-недопустимый');
export const normalizationStream = (pairDefinition = pair) => program('поток-нормализации-Unicode', [
  matchesInterval, hangul, expandPoint, classOf, pairDefinition, insert, attempt, composePasses,
  composeMarks, step, decomposition, chunk,
], {
  скаляры:inputs,
  длина:count(sequence),
  форма:get('форма'),
  конец:get('конец'),
  поток:choose(eq(get('состояние'),nil),empty,get('состояние')),
  версия:eq(get('версия'),profile.ucd),
  'форма-известна':equalsAny(normalForm,forms),
  профиль:and(eq(optional(cursorState,'профиль'),version),eq(optional(cursorState,'форма'),normalForm)),
  открыт:and(v('профиль'),eq(at(cursorState,'завершён'),no)),
  'флаг-конца':or(eq(end,yes),eq(end,no)),
  предел:lt(64,size),
  'скаляры-в-пределе':choose(v('предел'),array(),sequence),
  'префикс-скаляров':prefix(map(v('скаляры-в-пределе'),'скаляр',choose(isScalar(point),1,0))),
  позиции:choose(v('предел'),array(),indices(sequence)),
  'первый-недопустимый':sum(map(v('позиции'),'номер', choose(lt(index,size),
    choose(eq(at(v('префикс-скаляров'),add(index,1)),add(index,1)),1,0),0))),
  действителен:[v('версия'),v('форма-известна'),v('открыт'),v('флаг-конца'),
    not(v('предел')),eq(firstInvalid,size)].reduce(and),
  композиция:equalsAny(normalForm,['NFC','NFKC']),
  совместимая:equalsAny(normalForm,['NFKD','NFKC']),
  начало:choose(valid,{основа:at(cursorState,'основа'), знаки:at(cursorState,'знаки'), выход:''},
    {основа:nil, знаки:array(), выход:''}),
  ...chain(groups,'группа',v('начало'),(i,prior) => choose(and(valid,lt(i*groupSize,size)),
    call(`группа-${i}`,chunk.идентификатор,{
      ...config, композиция:v('композиция'), совместимая:v('совместимая'),
      раскрытия:get('раскрытия'), скаляры:sequence, сдвиг:i*groupSize, состояние:prior,
    }),prior)),
  хвост:choose(and(valid,end),at(call('конец',composeMarks.идентификатор,{
    основа:at(result,'основа'),знаки:at(result,'знаки'),пары:get('пары'),композиция:v('композиция'),
  }),'текст'),''),
}, choose(valid,{
  состояние:{
    профиль:version, форма:normalForm, завершён:end, принято:add(at(cursorState,'принято'),size),
    основа:choose(end,nil,at(result,'основа')), знаки:choose(end,array(),at(result,'знаки')),
  },
  выход:cat(at(result,'выход'),v('хвост')),
}, [
  ['версия','версия-данных'], ['форма-известна','форма-нормализации'],
  ['профиль','профиль-состояния'], ['открыт','конец-потока'], ['флаг-конца','флаг-конца'],
].reduceRight((otherwise,[condition,code]) => choose(not(v(condition)),refusal(code,nil),otherwise),
  choose(v('предел'),refusal('предел',nil),refusal('не-скаляр',add(at(cursorState,'принято'),firstInvalid))))));

if (process.argv[1] === fileURLToPath(import.meta.url))
  process.stdout.write(JSON.stringify(normalizationStream())+'\n');
