import {
  add, at, call, cat, choose, coalesce, definition, find, len, lt, min,
  nil, present, program, slice, sub, v,
} from './выражения.mjs';

const input = v('вход');
const text = v('текст');
const start = v('начало');
const end = v('конец');
const section = v('раздел');
const select = (key) => at(input, key);
const field = (site, from) => call(site, 'позиционный-параметр', { текст: text, начало: from });
const lookup = (marker, from) => coalesce(find(text, marker, from), len(text));

const parameter = definition('позиционный-параметр', {
  текст: select('текст'),
  начало: select('начало'),
  'позиция-поиска': sub(start, 1),
  'разделитель': lookup('|', v('позиция-поиска')),
  'перевод-строки': lookup('\n', v('позиция-поиска')),
  'закрытие': lookup('}}', v('позиция-поиска')),
  конец: min(v('разделитель'), min(v('перевод-строки'), v('закрытие'))),
}, { значение: slice(text, start, end), следующий: add(end, 1) });

const lemma = definition('пара-лемма-и-тип', {
  текст: select('текст'),
  маркер: select('маркер'),
  позиция: find(text, v('маркер')),
  начало: add(coalesce(v('позиция'), 0), len(v('маркер'))),
}, choose(present(v('позиция')), call('два-параметра', 'лемма-и-тип', { текст: text, начало: start }), nil), 'объект', 'JSON');

const lemmaFields = definition('лемма-и-тип', {
  текст: select('текст'),
  лемма: field('лемма', select('начало')),
  тип: field('тип', at(v('лемма'), 'следующий')),
}, { параметр: at(v('тип'), 'значение') });

const morphologyMarker = '\n{{Форма-сущ|';
const nounForm = definition('именная-форма', {
  текст: select('текст'),
  позиция: find(text, morphologyMarker),
  начало: add(coalesce(v('позиция'), 0), morphologyMarker.length),
}, choose(present(v('позиция')), call('три-параметра', 'параметры-именной-формы', {
  текст: text, начало: start,
}), nil), 'объект', 'JSON');

const formFields = definition('параметры-именной-формы', {
  текст: select('текст'),
  лемма: field('лемма', select('начало')),
  падеж: field('падеж', at(v('лемма'), 'следующий')),
  число: field('число', at(v('падеж'), 'следующий')),
}, { лемма: at(v('лемма'), 'значение'), падеж: at(v('падеж'), 'значение'), число: at(v('число'), 'значение') });

const out = program('извлечь-русские-морфологические-признаки', [
  parameter, lemma, lemmaFields, nounForm, formFields,
], {
  текст: cat(' ', '\n', select('текст')),
  'начало-русского': find(text, '\n= {{-ru-'),
  начало: coalesce(v('начало-русского'), len(text)),
  конец: lookup('\n= {{-', start),
  раздел: cat(' ', slice(text, start, end)),
  'класс-имени': call('именная-лемма', 'пара-лемма-и-тип', { текст: section, маркер: '\n{{сущ-ru|' }),
  'класс-глагола': call('глагольная-лемма', 'пара-лемма-и-тип', { текст: section, маркер: '\n{{гл-ru|' }),
  'именная-форма': call('именная-форма', 'именная-форма', { текст: section }),
}, choose(lt(start, end), {
  заголовок: select('заголовок'), страница: select('страница'), ревизия: select('ревизия'),
  предлог: present(find(section, '\n{{prep ru')),
  наречие: present(find(section, '\n{{adv ru')),
  склонение: v('класс-имени'), спряжение: v('класс-глагола'),
  словоформа: v('именная-форма'),
}, { отказ: 'русский раздел отсутствует' }));

process.stdout.write(JSON.stringify(out) + '\n');
