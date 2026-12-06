import {
  add, and, array, at, call, cat, choose, coalesce, definition, eq, find, len, lt, min,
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

const namedParameter = definition('именованный-параметр', {
  текст: select('текст'),
  маркер: select('маркер'),
  позиция: find(text, v('маркер')),
  начало: add(coalesce(v('позиция'), 0), len(v('маркер'))),
}, choose(present(v('позиция')), field('значение', start), nil), 'объект', 'JSON');

const named = (site, source, marker) => call(site, 'именованный-параметр', { текст: source, маркер: marker });
const namedForm = definition('именованная-форма', {
  текст: select('текст'),
  позиция: find(text, '\n{{Форма-сущ\n'),
}, choose(present(v('позиция')), call('параметры', 'именованные-параметры-формы', {
  текст: text, начало: v('позиция'),
}), nil), 'объект', 'JSON');

const namedFormFields = definition('именованные-параметры-формы', {
  текст: select('текст'),
  начало: select('начало'),
  конец: lookup('\n}}', start),
  шаблон: cat(' ', slice(text, start, end)),
  база: named('база', v('шаблон'), '\n|база='),
  падеж: named('падеж', v('шаблон'), '\n|падеж='),
  число: named('число', v('шаблон'), '\n|число='),
  язык: named('язык', v('шаблон'), '\n|язык='),
}, choose(and(and(present(v('база')), present(v('падеж'))), and(present(v('число')), present(v('язык')))),
  choose(eq(at(v('язык'), 'значение'), 'ru'), {
    лемма: at(v('база'), 'значение'), падеж: at(v('падеж'), 'значение'), число: at(v('число'), 'значение'),
  }, nil), nil), 'объект', 'JSON');

const prepMarker = '\n{{prep ru';
const prepCases = definition('падежи-управления', {
  текст: select('текст'),
  начало: select('начало'),
  'после-маркера': add(start, prepMarker.length),
  'форма-шаблона': slice(text, v('после-маркера'), add(v('после-маркера'), 1)),
  конец: lookup(choose(eq(v('форма-шаблона'), '|'), '\n', '\n}}'), v('после-маркера')),
  шаблон: cat(' ', slice(text, start, end)),
  параметр: named('управление', v('шаблон'), '|п='),
  значение: choose(present(v('параметр')), at(v('параметр'), 'значение'), ''),
  'поисковая-строка': cat(' ', v('значение')),
}, ['соединить-массивы',
  choose(eq(v('значение'), 'род.'), array('р'), array()),
  choose(present(find(v('поисковая-строка'), 'винительном')), array('в'), array()),
  choose(present(find(v('поисковая-строка'), 'предложном')), array('п'), array()),
], 'объект', 'массив');

const pronoun = definition('личное-местоимение', {
  текст: select('текст'),
  начало: select('начало'),
  конец: lookup('\n}}', start),
  шаблон: cat(' ', slice(text, start, end)),
  лицо: named('лицо', v('шаблон'), '\n|лицо='),
  число: named('число', v('шаблон'), '\n|число='),
  'код-числа': choose(present(v('число')), at(v('число'), 'значение'), ''),
  'нормализованное-число': choose(eq(v('код-числа'), '1'), 'ед',
    choose(eq(v('код-числа'), 'мн'), 'мн', nil)),
}, choose(and(present(v('лицо')), present(v('нормализованное-число'))), {
  лицо: at(v('лицо'), 'значение'), число: v('нормализованное-число'), падеж: 'и',
}, nil), 'объект', 'JSON');

const out = program('извлечь-русские-морфологические-признаки', [
  parameter, lemma, lemmaFields, nounForm, formFields, namedParameter, namedForm, namedFormFields, prepCases, pronoun,
], {
  текст: cat(' ', '\n', select('текст')),
  'начало-русского': find(text, '\n= {{-ru-'),
  начало: coalesce(v('начало-русского'), len(text)),
  конец: lookup('\n= {{-', start),
  раздел: cat(' ', slice(text, start, end)),
  'класс-имени': call('именная-лемма', 'пара-лемма-и-тип', { текст: section, маркер: '\n{{сущ-ru|' }),
  'класс-глагола': call('глагольная-лемма', 'пара-лемма-и-тип', { текст: section, маркер: '\n{{гл-ru|' }),
  'именная-форма': call('именная-форма', 'именная-форма', { текст: section }),
  'именованная-форма': choose(present(v('именная-форма')), nil,
    call('именованная-форма', 'именованная-форма', { текст: section })),
  предлог: find(section, prepMarker),
  'маркер-местоимения': find(section, '\n{{мест ru\n'),
  местоимение: choose(present(v('маркер-местоимения')),
    call('местоимение', 'личное-местоимение', { текст: section, начало: v('маркер-местоимения') }), nil),
  управляет: choose(present(v('предлог')),
    call('падежи', 'падежи-управления', { текст: section, начало: v('предлог') }), array()),
}, choose(lt(start, end), {
  заголовок: select('заголовок'), страница: select('страница'), ревизия: select('ревизия'),
  предлог: present(v('предлог')), управляет: v('управляет'),
  наречие: present(find(section, '\n{{adv ru')),
  склонение: v('класс-имени'), спряжение: v('класс-глагола'),
  словоформа: coalesce(v('именная-форма'), v('именованная-форма')),
  местоимение: v('местоимение'),
}, { отказ: 'русский раздел отсутствует' }));

out.версия = 3;
process.stdout.write(JSON.stringify(out) + '\n');
