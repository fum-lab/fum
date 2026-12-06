import { readFileSync } from 'node:fs';
import {
  add, and, array, at, call, cat, choose, coalesce, definition, eq, find, join,
  len, lt, map, nil, no, optional, or, present, program, slice, sub, v, yes,
} from './выражения.mjs';

const read = (path) => JSON.parse(readFileSync(new URL(path, import.meta.url), 'utf8'));
const release = read('./релиз.json');
const sample = read('./образец.json');
const existingLayout = read('../../../../../fuma/packages/текстовый-буфер/разложить-строки.json');
const input = v('вход');
const select = (name) => at(input, name);
const indices = Array.from({ length: 64 }, (_, number) => number);
const i = v('позиция');
const atIndex = (name, offset = 0) => at(v(name), offset ? add(i, offset) : i);
const each = (expression) => map(v('индексы'), 'позиция', expression);
const concat = (...items) => ['соединить-массивы', ...items];
const flatten = (name) => concat(...indices.map((index) => at(v(name), index)));
const alphabet = 'абвгдеёжзийклмнопрстуфхцчшщъыьэюя';
const lower = Object.fromEntries([...alphabet].flatMap((letter) =>
  [[letter, letter], [letter.toUpperCase(), letter]]));
const size = v('длина');
const source = v('текст');

function literal(value) {
  if (value === null) return nil;
  if (typeof value === 'boolean') return value ? yes : no;
  if (Array.isArray(value)) return array(...value.map(literal));
  if (typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, literal(item)]));
  }
  return value;
}

const word = definition('слово-с-границами', {
  текст: select('текст'), нормализовано: select('нормализовано'), начало: select('начало'),
  'граница-в-маске': find(select('маска'), '.', add(v('начало'), 1)),
  конец: sub(coalesce(v('граница-в-маске'), add(select('длина'), 1)), 1),
}, {
  от: v('начало'), до: v('конец'),
  строка: slice(source, v('начало'), v('конец')),
  слово: slice(v('нормализовано'), v('начало'), v('конец')),
});

const tokenize = definition('выделить-русские-слова', {
  текст: select('текст'),
  длина: ['потребовать-диапазон', len(source), 0, 64],
  индексы: array(...indices),
  алфавит: lower,
  символы: each(choose(lt(i, size), slice(source, i, add(i, 1)), '')),
  'нижний-регистр': each(optional(v('алфавит'), atIndex('символы'))),
  нормализовано: join(each(coalesce(atIndex('нижний-регистр'), atIndex('символы')))),
  'коды-слов': each(choose(present(atIndex('нижний-регистр')), 'W', '.')),
  маска: cat(' ', join(v('коды-слов'))),
  'маска-пробелов': cat(' ', join(each(choose(eq(atIndex('символы'), ' '), 'S', 'X')))),
  'начала-слов': each(choose(eq(atIndex('коды-слов'), 'W'),
    choose(eq(i, 0), yes, eq(at(v('коды-слов'), sub(i, 1)), '.')), no)),
  слоты: each(choose(atIndex('начала-слов'), array(call('выделение', 'слово-с-границами', {
    текст: source, нормализовано: v('нормализовано'), маска: v('маска'), длина: size, начало: i,
  })), array())),
}, {
  длина: size, текст: source, 'маска-пробелов': v('маска-пробелов'), токены: flatten('слоты'),
});

const emptyEntry = {
  предлог: no, наречие: no, словоформа: nil, склонение: nil, спряжение: nil, управляет: array(),
  заголовок: nil, страница: nil, ревизия: nil,
};
const analyze = definition('морфологические-признаки-слова', {
  слово: select('токен'),
  следующий: select('следующий'),
  словарь: select('словарь'),
  запись: coalesce(optional(v('словарь'), at(v('слово'), 'слово')), emptyEntry),
  справа: choose(present(v('следующий')),
    coalesce(optional(v('словарь'), at(v('следующий'), 'слово')), emptyEntry), emptyEntry),
  'граница-справа': find(select('маска-пробелов'), 'X', at(v('слово'), 'до')),
  'контакт-через-пробел': choose(present(v('следующий')),
    eq(v('граница-справа'), add(at(v('следующий'), 'от'), 1)), no),
  'форма-справа': at(v('справа'), 'словоформа'),
  'падеж-справа': choose(present(v('форма-справа')), at(v('форма-справа'), 'падеж'), nil),
  'подходящие-падежи': ['сумма', map(at(v('запись'), 'управляет'), 'падеж',
    choose(eq(v('падеж'), v('падеж-справа')), 1, 0))],
  связь: and(v('контакт-через-пробел'), lt(0, v('подходящие-падежи'))),
  предлог: at(v('запись'), 'предлог'),
  наречие: at(v('запись'), 'наречие'),
  'наречие-справа': and(v('контакт-через-пробел'), at(v('справа'), 'наречие')),
  роль: choose(v('предлог'),
    choose(v('связь'), 'предлог',
      choose(v('наречие'), choose(v('наречие-справа'), 'наречие', 'неоднозначно'), 'предлог')),
    choose(v('наречие'), 'наречие',
      choose(present(at(v('запись'), 'спряжение')), 'глагол',
        choose(or(present(at(v('запись'), 'склонение')), present(at(v('запись'), 'словоформа'))),
          'существительное', 'неизвестно')))),
  словоформа: at(v('запись'), 'словоформа'),
  лемма: choose(present(v('словоформа')), at(v('словоформа'), 'лемма'), at(v('запись'), 'заголовок')),
  управление: choose(and(eq(v('роль'), 'предлог'), v('связь')), {
    'тип-связи': 'управление', от: at(v('слово'), 'от'), до: at(v('следующий'), 'до'),
    зависимое: at(v('следующий'), 'от'), падеж: v('падеж-справа'),
  }, nil),
}, {
  строка: at(v('слово'), 'строка'), от: at(v('слово'), 'от'), до: at(v('слово'), 'до'),
  роль: v('роль'), управление: v('управление'), лемма: v('лемма'),
  'кандидаты-роли': choose(and(v('предлог'), v('наречие')), array('предлог', 'наречие'),
    choose(eq(v('роль'), 'неизвестно'), array(), array(v('роль')))),
  словоформа: v('словоформа'), склонение: at(v('запись'), 'склонение'), спряжение: at(v('запись'), 'спряжение'),
  источник: choose(present(at(v('запись'), 'страница')),
    { страница: at(v('запись'), 'страница'), ревизия: at(v('запись'), 'ревизия') }, nil),
});

const morph = definition('морфология-русского-текста', {
  разбиение: call('выделить', 'выделить-русские-слова', { текст: select('текст') }),
  токены: at(v('разбиение'), 'токены'),
  словарь: select('данные'),
  индексы: array(...indices),
  слоты: each(choose(lt(i, ['длина', v('токены')]), array(call('анализ', 'морфологические-признаки-слова', {
    токен: atIndex('токены'), следующий: optional(v('токены'), add(i, 1)),
    словарь: v('словарь'), 'маска-пробелов': at(v('разбиение'), 'маска-пробелов'),
  })), array())),
}, { версия: select('версия'), текст: select('текст'), длина: at(v('разбиение'), 'длина'), токены: flatten('слоты') });

const boundaries = definition('запрещённые-границы-переноса', {
  длина: select('длина'), токены: select('токены'), индексы: array(...indices),
  слоты: each(choose(lt(i, ['длина', v('токены')]),
    choose(present(at(atIndex('токены'), 'управление')), array(at(atIndex('токены'), 'управление')), array()),
    array())),
  связи: flatten('слоты'),
  'внутри-связи': each(['сумма', map(v('связи'), 'связь', choose(
    and(lt(at(v('связь'), 'от'), i), lt(i, at(v('связь'), 'до'))), 1, 0,
  ))]),
  'флаги-слоты': each(choose(lt(i, size), array(lt(0, atIndex('внутри-связи'))), array())),
}, { связи: v('связи'), запрещены: concat(flatten('флаги-слоты'), array(no)) });

const forest = definition('лес-управления', {
  токены: select('токены'), связи: select('связи'), индексы: array(...indices),
  дуги: map(v('связи'), 'связь', {
    главное: at(v('связь'), 'от'), зависимое: at(v('связь'), 'зависимое'),
    отношение: 'управление', падеж: at(v('связь'), 'падеж'),
  }),
  'смещения-токенов': map(v('токены'), 'токен', at(v('токен'), 'от')),
  'число-входящих': each(choose(lt(i, ['длина', v('смещения-токенов')]),
    ['сумма', map(v('дуги'), 'дуга',
      choose(eq(at(v('дуга'), 'зависимое'), atIndex('смещения-токенов')), 1, 0))], 0)),
  слоты: each(choose(and(lt(i, ['длина', v('смещения-токенов')]), eq(atIndex('число-входящих'), 0)),
    array(atIndex('смещения-токенов')), array())),
}, {
  состояние: 'частичный', узлы: v('смещения-токенов'), дуги: v('дуги'), корни: flatten('слоты'),
});

const atom = definition('атом-раскладки', {
  начало: select('начало'),
  'последняя-координата': find(select('маска'), 'A', add(v('начало'), 1)),
  конец: sub(v('последняя-координата'), 1),
  текст: select('текст'),
  префиксы: select('префиксы'),
  строка: slice(source, v('начало'), v('конец')),
}, {
  от: v('начало'), до: v('конец'),
  ширина: sub(at(v('префиксы'), v('конец')), at(v('префиксы'), v('начало'))),
  пробел: eq(v('строка'), ' '),
});

const stdLayout = {
  идентификатор: 'штатная-раскладка', версия: 1, вход: 'объект', выход: 'массив',
  граф: existingLayout.шаги[0].аргументы.граф,
};
const endpoint = (coordinate) => choose(eq(coordinate, ['длина', v('атомы')]), size,
  at(v('атомы'), coordinate, 'от'));
const layout = definition('раскладка-с-защитой-словосочетаний', {
  текст: select('текст'), длина: select('длина'), ширина: select('ширина'),
  продвижения: select('продвижения'), запреты: select('запрещены'),
  индексы: array(...indices),
  префиксы: ['префиксные-суммы', v('продвижения')],
  маска: cat(' ', join(map(v('запреты'), 'запрет', choose(v('запрет'), 'F', 'A')))),
  'начала-атомов': each(choose(lt(i, size), eq(atIndex('запреты'), no), no)),
  слоты: each(choose(atIndex('начала-атомов'), array(call('атом', 'атом-раскладки', {
    начало: i, текст: source, префиксы: v('префиксы'), маска: v('маска'),
  })), array())),
  атомы: flatten('слоты'),
  'переполненные-слоты': each(choose(lt(i, ['длина', v('атомы')]),
    choose(lt(v('ширина'), at(atIndex('атомы'), 'ширина')),
      array({ от: at(atIndex('атомы'), 'от'), до: at(atIndex('атомы'), 'до') }), array()), array())),
  диапазоны: call('разбиение-атомов', 'штатная-раскладка', {
    ширина: v('ширина'),
    продвижения: map(v('атомы'), 'атом', at(v('атом'), 'ширина')),
    пробелы: map(v('атомы'), 'атом', at(v('атом'), 'пробел')),
  }),
}, {
  строки: map(v('диапазоны'), 'строка', array(endpoint(at(v('строка'), 0)), endpoint(at(v('строка'), 1)))),
  переполнение: flatten('переполненные-слоты'),
});

const pipeline = definition('морфология-и-раскладка', {
  разбор: call('морфология', 'морфология-русского-текста', input),
  границы: call('границы', 'запрещённые-границы-переноса', v('разбор')),
  синтаксис: call('структура', 'лес-управления', {
    токены: at(v('разбор'), 'токены'), связи: at(v('границы'), 'связи'),
  }),
  раскладка: call('раскладка', 'раскладка-с-защитой-словосочетаний', {
    текст: select('текст'), ширина: select('ширина'), продвижения: select('продвижения'),
    длина: at(v('разбор'), 'длина'), запрещены: at(v('границы'), 'запрещены'),
  }),
}, { разбор: v('разбор'), границы: v('границы'), синтаксис: v('синтаксис'), раскладка: v('раскладка') });

const dictionary = Object.fromEntries(sample.map((record) => [record.заголовок, literal(record)]));
const out = program('морфология-запретные-границы-раскладка', [
  word, tokenize, analyze, morph, boundaries, forest, atom, stdLayout, layout, pipeline,
], {
  'есть-перевод-строки': ['сумма', map(array('\n', '\r', '\r\n', '\u2028', '\u2029'),
    'разделитель', choose(present(find(cat(' ', select('текст')), v('разделитель'))), 1, 0))],
  'отрицательных-продвижений': ['сумма', map(select('продвижения'), 'продвижение', choose(lt(v('продвижение'), 0), 1, 0))],
}, choose(and(eq(select('версия'), release.версия), eq(select('данные'), dictionary)),
  choose(and(eq(len(select('текст')), ['длина', select('продвижения')]), and(
    and(lt(0, select('ширина')), eq(v('отрицательных-продвижений'), 0)), eq(v('есть-перевод-строки'), 0),
  )),
  call('текст-и-раскладка', 'морфология-и-раскладка', input),
  { отказ: 'несогласованные продвижения или перевод строки вне профиля' }),
  { отказ: 'несовместимая версия или содержимое данных' }));

out.версия = 2;
process.stdout.write(JSON.stringify(out) + '\n');
