import {readFileSync} from 'node:fs';
import {add, and, array, at, call, cat, choose, coalesce, definition, eq, len, lt, map, nil, no,
  optional, or, present, program, slice, sub, v, yes} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const separator = '\n';
const batchSize = manifest['токенов-в-порции'];
const input = v('вход');
const stack = v('путь');
const top = v('верх');
const tag = v('тег');
const closer = v('закрытие');
const selectors = Object.fromEntries(manifest.поля.map(field => [
  [field.файл, ...field.родители, field.открытие].join(separator), field.вид,
]));
const candidateOpenings = Object.fromEntries(manifest.поля.map(field => [field.открытие, field.вид]));
const forward = (source, token, from) => ['найти-графемы', source, token, from, 1];
const backward = (source, token, from) => ['найти-графемы', source, token, from, -1];
const starts = (source, token) => choose(lt(len(source), len(token)), no,
  eq(slice(source, 0, len(token)), token));
const ends = (source, token) => choose(lt(len(source), len(token)), no,
  eq(slice(source, sub(len(source), len(token)), len(source)), token));
const headName = source => slice(source, 1, coalesce(forward(source, ' ', 0), sub(len(source), 1)));
const whitespace = value => [' ', '\t', '\r', '\n'].map(symbol => eq(value, symbol)).reduce(or);
const oneOf = (value, options) => options.map(symbol => eq(value, symbol)).reduce(or);

const raw = v('сырой-тег');
const chars = v('знаки');
const symbol = v('знак');
const index = v('индекс');
const before = optional(chars, sub(index, 1));
const quotes = v('дважды-кавычки');
const quoteCount = at(quotes, index);
const insideQuote = lt(['умножить', ['разделить-неотрицательные-вниз', quoteCount, 2], 2], quoteCount);
const spacingVariants = ['\t', '\n', '\r', '\r\n', '  ', ' =', '= ', ' >', ' />', ' ?>'];
const spacingTests = spacingVariants.map((target, i) => ['проба-' + i, present(forward(raw, target, 0))]);
const following = v('следующая');
const noBefore = oneOf(v('предыдущая'), [nil, '=', '<', '/']);
const noAfter = oneOf(following, [nil, '=', '>', '/', '?']);

const canonicalSpace = definition('автомат-пробелов-тега-LDML', {
  знаки: at(input, 'знаки'),
  индекс: at(input, 'индекс'),
  'границы-слов': at(input, 'границы-слов'),
  'дважды-кавычки': at(input, 'дважды-кавычки'),
  знак: at(chars, index),
  'следующий-индекс': forward(v('границы-слов'), 'x', index),
  'следующая': choose(present(v('следующий-индекс')), at(chars, v('следующий-индекс')), nil),
  предыдущая: before,
  'слева-не-оставлять': or(whitespace(v('предыдущая')), noBefore),
  'справа-не-оставлять': noAfter,
  'оставить-пробел': choose(or(v('слева-не-оставлять'), v('справа-не-оставлять')), no, yes),
}, {знак: choose(and(whitespace(symbol), choose(insideQuote, no, yes)),
  choose(v('оставить-пробел'), ' ', ''), symbol)});

const normalize = definition('нормализовать-метку-LDML', {
  'сырой-тег': at(input, 'текст'),
  знаки: at(input, 'знаки'),
  длина: ['длина', chars],
  'следующие-индексы': ['префиксные-суммы', map(chars, 'знак', 1)],
  'дважды-кавычки': ['префиксные-суммы', map(chars, 'знак', choose(eq(symbol, '"'), 1, 0))],
  'границы-слов': ['соединить-строки', '', map(chars, 'знак', choose(whitespace(symbol), ' ', 'x'))],
  ...Object.fromEntries(spacingTests),
  'нужна-нормализация': spacingTests.map(([name]) => v(name)).reduce(or),
}, {тег: choose(v('нужна-нормализация'),
  ['соединить-строки', '', map(v('следующие-индексы'), 'индекс',
    choose(lt(index, v('длина')), at(call('пробел', canonicalSpace.идентификатор, {
      знаки: chars, индекс: index, 'границы-слов': v('границы-слов'), 'дважды-кавычки': quotes,
    }), 'знак'), ''))], raw)});

const entry = v('запись');
const emit = (path, event = nil) => ({путь: path, событие: event});
const reject = (code, offset = v('адрес')) => emit(stack, {отказ: code, смещение: offset, путь: stack});
const step = definition('шаг-выбора-LDML', {
  запись: at(input, 'токен'),
  адрес: at(entry, 'смещение'),
  файл: at(input, 'файл'),
  путь: at(input, 'путь'),
  тег: at(call('норма-начала', normalize.идентификатор, at(entry, 'начало')), 'тег'),
  закрытие: choose(present(at(entry, 'конец')),
    at(call('норма-конца', normalize.идентификатор, at(entry, 'конец')), 'тег'), nil),
  'закрытие-тега': starts(tag, '</'),
  'граница-верха': backward(stack, separator, len(stack)),
  верх: choose(present(v('граница-верха')), slice(stack, add(v('граница-верха'), 1), len(stack)), ''),
  'имя-верха': choose(eq(top, ''), '', headName(top)),
  'правильное-закрытие': eq(tag, cat('</', v('имя-верха'), '>')),
  'имя': headName(tag),
  'правильный-лист': eq(closer, cat('</', v('имя'), '>')),
  'пустой-лист': ends(tag, '/>'),
  'пролог': [
    '<?xml version="1.0" encoding="UTF-8"?>',
    '<!DOCTYPE ldml SYSTEM "../../common/dtd/ldml.dtd">',
    '<!DOCTYPE supplementalData SYSTEM "../../common/dtd/ldmlSupplemental.dtd">',
  ].map(text => eq(tag, text)).reduce(or),
  'декларация': or(starts(tag, '<!'), starts(tag, '<?')),
  'вид-поля': optional(candidateOpenings, tag),
  'ключ-поля': cat(v('файл'), stack, separator, tag),
  'выбранное-поле': optional(selectors, v('ключ-поля')),
  'лист': choose(present(v('вид-поля')), {
    вид: v('вид-поля'), выбор: v('выбранное-поле'),
    текст: choose(present(closer), cat(tag, at(entry, 'тело'), closer), tag),
    смещение: v('адрес'), путь: stack,
  }, nil),
  'после-закрытия': choose(and(present(v('граница-верха')), v('правильное-закрытие')),
    emit(slice(stack, 0, v('граница-верха'))), reject('закрытие-тега')),
  'после-разметки': choose(v('закрытие-тега'), v('после-закрытия'),
    choose(present(closer),
      choose(v('правильный-лист'), emit(stack, v('лист')), reject('закрытие-тега', at(entry, 'адрес-закрытия'))),
      choose(v('пустой-лист'), emit(stack, v('лист')), emit(cat(stack, separator, tag))))),
}, choose(v('декларация'),
  choose(and(eq(stack, ''), v('пролог')), emit(stack), reject('декларация')), v('после-разметки')));

const states = {};
for (let index = 0; index < batchSize; ++index) {
  const token = optional(v('токены'), index);
  const stackBefore = index === 0 ? at(input, 'путь') : at(v('шаг-' + (index - 1)), 'путь');
  states['шаг-' + index] = choose(present(token),
    call('токен-' + index, step.идентификатор, {токен: token, путь: stackBefore, файл: v('файл')}),
    emit(stackBefore));
}
const name = 'структурно-выбрать-LDML';
const output = program(name, [canonicalSpace, normalize, step], {
  файл: at(input, 'файл'), токены: at(input, 'токены'), ...states,
}, {
  путь: at(v('шаг-' + (batchSize - 1)), 'путь'),
  события: array(...Array.from({length: batchSize}, (_, index) => at(v('шаг-' + index), 'событие'))),
});
process.stdout.write(JSON.stringify(output) + '\n');
