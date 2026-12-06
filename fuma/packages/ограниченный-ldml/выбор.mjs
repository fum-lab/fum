import {readFileSync} from 'node:fs';
import {add, and, array, at, call, cat, choose, coalesce, definition, eq, len, lt, nil, no,
  optional, or, present, program, slice, v, yes} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const separator = '\n';
const batchSize = manifest['строк-в-порции'];
const input = v('вход');
const stack = v('путь');
const line = v('текст');
const end = v('длина');
const top = v('верх');
const tag = v('тег');
const pathKey = (file, parents, opening) => [file, ...parents, opening].join(separator);
const selectors = Object.fromEntries(manifest.поля.map(field => [
  pathKey(field.файл, field.родители, field.открытие), field.вид,
]));
const candidateOpenings = Object.fromEntries(manifest.поля.map(field => [field.открытие, field.вид]));
const forward = (source, token, from) => ['найти-графемы', source, token, from, 1];
const backward = (source, token, from) => ['найти-графемы', source, token, from, -1];
const starts = (source, token) => choose(lt(len(source), len(token)), no,
  eq(slice(source, 0, len(token)), token));
const ends = (source, token) => choose(lt(len(source), len(token)), no,
  eq(slice(source, ['вычесть', len(source), len(token)], len(source)), token));
const headName = (source, last) => {
  const space = forward(source, ' ', 0);
  return slice(source, 1, coalesce(space, last));
};
const emit = (path, comment, event = nil) => ({
  состояние: {путь: path, комментарий: comment}, событие: event,
});
const reject = code => emit(stack, v('комментарий'), {отказ: code, строка: v('адрес'), путь: stack});

const step = definition('шаг-выбора-LDML', {
  текст: at(at(input, 'строка'), 'текст'),
  адрес: at(at(input, 'строка'), 'адрес'),
  файл: at(input, 'файл'),
  путь: at(at(input, 'состояние'), 'путь'),
  комментарий: at(at(input, 'состояние'), 'комментарий'),
  длина: len(line),
  'открытие-комментария': starts(line, '<!--'),
  'закрытие-комментария': ends(line, '-->'),
  'открытие-разметки': starts(line, '<'),
  'закрытие-тега': starts(line, '</'),
  'конец-тега': forward(line, '>', 0),
  тег: choose(present(v('конец-тега')), slice(line, 0, add(v('конец-тега'), 1)), ''),
  'граница-верха': backward(stack, separator, len(stack)),
  верх: choose(present(v('граница-верха')), slice(stack, add(v('граница-верха'), 1), len(stack)), ''),
  'имя-верха': choose(eq(top, ''), '', headName(top, ['вычесть', len(top), 1])),
  'правильное-закрытие': eq(line, cat('</', v('имя-верха'), '>')),
  'имя': choose(eq(tag, ''), '', headName(tag, ['вычесть', len(tag), 1])),
  'закрывающая-метка': cat('</', v('имя'), '>'),
  'граница-листа': choose(present(v('конец-тега')), forward(line, '<', v('конец-тега')), nil),
  'парный-лист': and(ends(line, v('закрывающая-метка')),
    eq(v('граница-листа'), ['вычесть', end, len(v('закрывающая-метка'))])),
  'пустой-лист': and(eq(line, tag), ends(line, '/>')),
  'пролог': [
    '<?xml version="1.0" encoding="UTF-8" ?>',
    '<!DOCTYPE ldml SYSTEM "../../common/dtd/ldml.dtd">',
    '<!DOCTYPE supplementalData SYSTEM "../../common/dtd/ldmlSupplemental.dtd">',
  ].map(text => eq(line, text)).reduce(or),
  'декларация': or(starts(line, '<!'), starts(line, '<?')),
  'начало-поля': choose(v('пустой-лист'), line, tag),
  'вид-поля': optional(candidateOpenings, v('начало-поля')),
  'ключ-поля': cat(v('файл'), stack, separator, v('начало-поля')),
  'выбранное-поле': optional(selectors, v('ключ-поля')),
  'лист': choose(present(v('вид-поля')), {
    вид: v('вид-поля'), выбор: v('выбранное-поле'),
    текст: line, строка: v('адрес'), путь: stack,
  }, nil),
  'после-закрытия': choose(and(present(v('граница-верха')), v('правильное-закрытие')),
    emit(slice(stack, 0, v('граница-верха')), no), reject('закрытие-тега')),
  'после-разметки': choose(v('закрытие-тега'), v('после-закрытия'),
    choose(or(v('парный-лист'), v('пустой-лист')), emit(stack, no, v('лист')),
      choose(eq(line, tag), emit(cat(stack, separator, tag), no), reject('форма-разметки')))),
  'после-строки': choose(eq(end, 0), emit(stack, no),
    choose(v('декларация'),
      choose(and(eq(stack, ''), v('пролог')), emit(stack, no), reject('декларация')),
      choose(and(v('открытие-разметки'), present(v('конец-тега'))), v('после-разметки'), reject('форма-разметки')))),
}, choose(or(v('комментарий'), v('открытие-комментария')),
  emit(stack, choose(v('закрытие-комментария'), no, yes)), v('после-строки')));

const states = {};
for (let index = 0; index < batchSize; ++index) {
  const row = optional(v('строки'), index);
  const state = index === 0 ? at(input, 'состояние') : at(v('шаг-' + (index - 1)), 'состояние');
  states['шаг-' + index] = choose(present(row),
    call('строка-' + index, step.идентификатор, {строка: row, состояние: state, файл: v('файл')}),
    emit(at(state, 'путь'), at(state, 'комментарий')));
}
const name = 'структурно-выбрать-LDML';
const output = program(name, [step], {
  файл: at(input, 'файл'), строки: at(input, 'строки'), ...states,
}, {
  состояние: at(v('шаг-' + (batchSize - 1)), 'состояние'),
  события: array(...Array.from({length: batchSize}, (_, index) => at(v('шаг-' + index), 'событие'))),
});
process.stdout.write(JSON.stringify(output) + '\n');
