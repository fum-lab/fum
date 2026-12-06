import {add, and, array, at, call, choose, definition, eq, lt, map, nil, no, optional,
  or, present, program, sub, v, yes} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const input = v('вход');
const get = key => at(input, key);
const count = source => ['длина', source];
const bounded = (value, from, to) => ['потребовать-диапазон', value, from, to];
const positions = source => ['префиксные-суммы', map(source, 'элемент', 1)];
const inRange = (point, lo, hi) => and(lt(sub(lo, 1), point), lt(point, add(hi, 1)));
const isScalar = point => or(lt(point, 0xd800), lt(0xdfff, point));
const optAt = (source, index) => optional(source, index);

const hexName = 'число-hex-UCD';
const decimalName = 'число-dec-UCD';
const digit = v('байт');
const number = (name, radix, minDigits, maxDigits, limit) => {
  const size = v('длина');
  const bytes = v('байты');
  const digits = v('цифры');
  const ascii = sub(bounded(digit, 48, 57), 48);
  const converted = radix === 16 ? choose(lt(digit, 58), ascii, sub(bounded(digit, 65, 70), 55)) : ascii;
  return definition(name, {
    байты: get('байты'),
    длина: bounded(count(bytes), minDigits, maxDigits),
    цифры: map(bytes, 'байт', converted),
  }, {значение: bounded(['сумма', array(...Array.from({length: maxDigits}, (_, index) =>
    choose(lt(index, size),
      ['умножить', radix ** index, at(digits, sub(sub(size, 1), index))], 0)))], 0, limit)});
};
const hex = number(hexName, 16, 4, 6, 0x10ffff);
const decimal = number(decimalName, 10, 1, 3, 255);
const hexadecimal = (site, bytes) => at(call(site, hexName, {байты: bytes}), 'значение');
const scalar = point => bounded(choose(isScalar(point), point, -1), 0, 0x10ffff);

const propertyValue = v('значение');
const kinds = ['GCB','InCB','ExtPict','FCE'];
const enumValues = values => Object.fromEntries(values.map(value => [value, value]));
const gcbValues = enumValues(['CR','LF','Control','Extend','Regional_Indicator','Prepend',
  'SpacingMark','L','V','T','LV','LVT','ZWJ']);
const incbValues = enumValues(['Consonant','Extend','Linker']);
const range = definition('диапазон-свойства-UCD', {
  строка: get('строка'),
  вид: get('вид'),
  поле: at(v('строка'), 'имя'),
  значение: choose(eq(v('вид'), 'GCB'), at(gcbValues, v('поле')),
    choose(eq(v('вид'), 'InCB'),
      choose(eq(v('поле'), 'InCB'), at(incbValues, at(v('строка'), 'значение')), nil),
      choose(eq(v('вид'), 'ExtPict'),
        choose(eq(v('поле'), 'Extended_Pictographic'), 1, nil),
        choose(eq(v('поле'), 'Full_Composition_Exclusion'), 1, nil)))),
  границы: at(v('строка'), 'границы'),
  низ: choose(present(propertyValue), hexadecimal('низ', at(v('границы'), 0)), 0),
  верх: choose(present(propertyValue), hexadecimal('верх', at(v('границы'), 1)), 0),
}, {строка: choose(present(propertyValue),
  array(bounded(v('низ'), 0, v('верх')), v('верх'), propertyValue), nil)});

const properties = program('извлечь-диапазоны-UCD', [hex, range], {
  вид: at(enumValues(kinds), get('вид')),
  строки: get('строки'),
}, map(v('строки'), 'строка',
  at(call('свойство', range.идентификатор, {вид:v('вид'), строка:v('строка')}), 'строка')));

const row = v('строка');
const tokens = v('лексемы');
const head = v('первая');
const kind = v('метка');
const firstScalar = v('первая-цель');
const scalarSequence = v('декомпозиция');
const point = v('код');
const ccc = v('класс');
const exclusion = v('исключение');
const tags = Object.fromEntries([
  'circle','compat','final','font','fraction','initial','isolated','medial','narrow','noBreak',
  'small','square','sub','super','vertical','wide',
].map(tag => ['<' + tag + '>', tag]));
const lexical = v('лексема');
const decodeScalar = definition('скаляр-декомпозиции-UCD', {
  байты: get('байты'),
  число: hexadecimal('значение', v('байты')),
}, {значение: scalar(v('число'))});
const contains = definition('попадание-в-исключение-UCD', {
  диапазон: get('диапазон'),
  число: get('число'),
}, {вклад: choose(inRange(v('число'), at(v('диапазон'), 0), at(v('диапазон'), 1)), 1, 0)});
const unicodeRow = definition('свойства-строки-UnicodeData', {
  строка: get('строка'),
  код: hexadecimal('код', at(row, 'код')),
  класс: at(call('класс', decimalName, {байты: at(row, 'класс')}), 'значение'),
  лексемы: at(row, 'лексемы'),
  длина: bounded(count(tokens), 0, 19),
  первая: optAt(tokens, 0),
  метка: choose(present(head), optional(tags, at(head, 'текст')), nil),
  сдвиг: choose(present(kind), 1, 0),
  'число-скаляров': bounded(sub(v('длина'), v('сдвиг')), v('сдвиг'), 18),
  'числа': map(tokens, 'лексема', choose(present(optional(tags, at(lexical, 'текст'))), -1,
    at(call('скаляр', decodeScalar.идентификатор, {байты: at(lexical, 'байты')}), 'значение'))),
  декомпозиция: ['соединить-массивы', ...Array.from({length: 18}, (_, i) =>
    choose(lt(i, v('число-скаляров')),
      array(bounded(at(v('числа'), add(i, v('сдвиг'))), 0, 0x10ffff)), array()))],
  'каноническая-пара': and(eq(v('число-скаляров'), 2), choose(present(kind), no, yes)),
  'первая-цель': choose(v('каноническая-пара'), at(scalarSequence, 0), 0),
  'исключена-композиция': choose(v('каноническая-пара'),
    lt(0, ['сумма', map(get('исключения'), 'исключение',
      at(call('попадание', contains.идентификатор, {число:point, диапазон:exclusion}), 'вклад'))]), no),
}, {
  класс: choose(eq(ccc, 0), nil, array(point, point, ccc)),
  декомпозиция: choose(eq(v('число-скаляров'), 0), nil, array(scalar(point), kind, scalarSequence)),
  композиция: choose(and(v('каноническая-пара'), choose(v('исключена-композиция'), no, yes)),
    array(firstScalar, at(scalarSequence, 1), scalar(point)), nil),
});
const normalization = program('таблицы-нормализации-UCD', [hex, decimal, decodeScalar, contains, unicodeRow], {
  строки: get('строки'),
  исключения: get('исключения'),
}, map(v('строки'), 'строка', call('нормализация', unicodeRow.идентификатор,
  {строка: row, исключения: v('исключения')})));

const ordered = v('интервалы');
const i = v('номер');
const size = v('длина');
const current = at(ordered, i);
const before = at(ordered, sub(i, 1));
const marks = v('начала');
const isInList = lt(i, size);
const left = v('левый');
const right = v('правый');
const adjacent = definition('сопоставить-интервалы-UCD', {
  левый: get('левый'),
  правый: get('правый'),
  после: add(at(left, 1), 1),
  начало: at(right, 0),
}, {
  начало: choose(and(eq(v('после'), v('начало')), eq(at(left, 2), at(right, 2))), '.', 'x'),
  пересечение: choose(lt(v('начало'), v('после')), 1, 0),
});
const start = ['найти-графемы', v('метки'), 'x', add(i, 1), -1];
const startsAt = at(ordered, start);
const compact = program('сжать-интервалы-UCD', [adjacent], {
  интервалы: get('интервалы'),
  длина: count(ordered),
  позиции: positions(ordered),
  смежность: map(v('позиции'), 'номер',
    choose(and(lt(0, i), isInList), call('пара', adjacent.идентификатор, {левый:before,правый:current}),
      {начало:'x',пересечение:0})),
  начала: map(v('смежность'), 'пара', at(v('пара'), 'начало')),
  метки: ['соединить-строки', '', marks],
  пересечения: ['сумма', map(v('смежность'), 'пара', at(v('пара'), 'пересечение'))],
}, choose(lt(0, v('пересечения')), {отказ: 'пересечение-интервалов'}, {
  интервалы: map(v('позиции'), 'номер', choose(isInList,
    choose(eq(at(marks, add(i, 1)), 'x'), array(at(startsAt, 0), at(current, 1), at(current, 2)), nil), nil)),
}));

const output = {свойства: properties, нормализация: normalization, свёртка: compact}[process.argv[2]];
if (!output) throw new Error('Нужны свойства, нормализация или свёртка');
process.stdout.write(JSON.stringify(output) + '\n');
