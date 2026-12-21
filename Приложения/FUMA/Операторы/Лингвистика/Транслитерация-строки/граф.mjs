import { readFileSync } from 'node:fs';

const read = (path) => JSON.parse(readFileSync(new URL(path, import.meta.url), 'utf8'));
const context = read('../Определения/контекстная-ячейка.json');
const rows = read('../источник/ru.json').table;
const variable = (definition, name) => context.определения
  .find((item) => item.идентификатор === definition)
  .граф.переменные.find((item) => item.имя === name).значение;

const classes = variable('классифицировать-соседа', 'классы');
const cells = variable('выбрать-ячейку', 'таблица');
const limit = 128;
const names = process.argv[2] === '--имена-карточек';
const glyphs = process.argv[2] === '--глифы';
if (process.argv.length > 2 && !names && !glyphs) throw new Error('Неизвестный профиль графа');
const latin = 'abcdefghijklmnopqrstuvwxyz';
const russian = Object.keys(classes).join('');
const digits = '0123456789';


// Эти функции строят выражения FUMA. Обработка конкретного входа идёт в графе.
const v = (name) => ['переменная', name];
const get = (value, ...path) => ['путь', value, ...path];
const optional = (value, ...path) => ['путь-или-null', value, ...path];
const array = (...items) => ['массив', ...items];
const empty = ['null'];
const eq = (a, b) => ['равно', a, b];
const less = (a, b) => ['меньше', a, b];
const add = (a, b) => ['сложить', a, b];
const sub = (a, b) => ['вычесть', a, b];
const choose = (condition, yes, no) => ['если', condition, yes, no];
const either = (a, b) => choose(a, ['истина'], b);
const both = (a, b) => choose(a, b, ['ложь']);
const present = (value) => ['не-null', value];
const prefer = (value, fallback) => choose(present(value), value, fallback);
const map = (source, name, expression) => ['отобразить', source, name, expression];
const join = (source) => ['соединить-строки', '', source];
const length = (source) => ['число-графем', source];
const remove = (source, start, end) => get(['заменить-графемы', source, start, end, ''], 'текст');

const upper = (source) => source.toLocaleUpperCase('ru');
const accents = ['', '\u0300', '\u0301'];
const marks = { 'о̀': 1, 'у̀': 1, 'ю̀': 1, 'е́': 2, 'и́': 2, 'я́': 2 };
const uncased = { класс: 'nonLetter', регистр: 'N', знак: 0 };
const separators = names ? ' ' : ' \t\n.,:;!?—–-()«»\'"';
const alphabet = Object.fromEntries([...(digits + separators)].map((symbol) =>
  [symbol, { ...uncased, буква: symbol }]));
alphabet[''] = { ...uncased, буква: '' };

function addLetter(symbol, base, type, mark) {
  alphabet[symbol] = { буква: base, класс: type, регистр: 'l', знак: mark };
  alphabet[upper(symbol)] = { буква: base, класс: type, регистр: 'u', знак: mark };
}

for (const [letter, type] of Object.entries(classes)) addLetter(letter, letter, type, 0);
const latinTypes = {};
for (const row of rows) {
  const latinCell = row.scriptElements.Latn;
  if (/^[a-z]{1,2}$/.test(latinCell)) latinTypes[latinCell] ??= row.type;
}
if (names) {
  for (const letter of latin) addLetter(letter, letter, latinTypes[letter] ?? 'nonLetter', 0);
} else {
  for (const [symbol, mark] of Object.entries(marks)) addLetter(symbol, symbol[0], classes[symbol[0]], mark);
}
const izhitsa = rows.find((row) => row.scriptElements.Cyrl === 'ѵ');
if (!izhitsa || izhitsa.prefixContext !== 'nonConsonant' || izhitsa.postfixContext !== 'any') {
  throw new Error('Изменилась исходная ячейка ижицы');
}
if (!names) addLetter('ѵ', 'ѵ', izhitsa.type, 0);

function forms(target) {
  return array(...accents.map((accent) => {
    const accented = target.length > 1 && target.endsWith('h')
      ? target[0] + accent + target.slice(1)
      : target + accent;
    return {
      l: accented.normalize('NFC'),
      T: (upper(accented[0]) + accented.slice(1)).normalize('NFC'),
      U: upper(accented).normalize('NFC'),
    };
  }));
}

const targets = names ? {} : {
  'ѵ': array(izhitsa.scriptElements.Latn, izhitsa.scriptElements.Latn, empty, empty),
};
for (const [letter, entry] of Object.entries(cells)) {
  const values = entry.ячейки.slice(1);
  const a = entry['смещение-несогласной'];
  const b = entry['смещение-согласной'];
  const step = entry['шаг-гласной'];
  targets[letter] = array(...[a, a + step, b, b + step].map((index) => values[index].результат));
}

const variants = Object.fromEntries([...new Set(Object.values(targets)
  .flatMap((options) => options.slice(1).filter((value) => typeof value === 'string')))]
  .map((target) => [target, forms(target)]));

// У каждого блока своя переменная FUMA, чтобы в сгенерированном Swift
// ограничить размер одного выражения с литералами.
function table(name, values) {
  const groups = {};
  const indexed = {};
  let offset = 0;
  let group = [];
  for (const [key, value] of Object.entries(values)) {
    if (group.length === 8) {
      groups[name + '-' + offset] = array(...group);
      offset += group.length;
      group = [];
    }
    indexed[key] = offset + group.length;
    group.push(value);
  }
  groups[name + '-' + offset] = array(...group);
  return {
    ...groups,
    [name]: ['соединить-массивы', ...Object.keys(groups).map(v)],
    [name + '-индексы']: indexed,
  };
}

const i = v('индекс');
const text = glyphs ? get(v('вход'), 'графемы') : names ? v('название') : v('вход');
const n = v('длина');
const pad = (values) => ['соединить-массивы', array('N'), values, array('N')];
const item = (name, offset = 1) => get(v(name), add(i, offset));
const record = (key, offset = 1) => get(item('сведения', offset), key);
const canJoin = (code) => either(eq(code, 'U'), eq(code, 'u'));
const near = (name) => either(canJoin(item(name, 0)), canJoin(item(name, 2)));
const key = (name) => get(v('последовательность'), name);
const symbolAt = (source, size) => choose(less(i, size),
  remove(remove(source, add(i, 1), size), 0, i), '');
const selectSymbol = symbolAt(text, n);
const indices = ['соединить-массивы', ...[0, 64].map((offset) => array(
  ...Array.from({ length: 64 }, (_, index) => offset + index),
))];
const eachIndex = (expression) => map(v('индексы'), 'индекс', expression);
const search = (source, pattern, reverse = false) => [
  'найти-графемы', source, pattern, reverse ? length(source) : 0, reverse ? -1 : 1,
];
const raw = item('исходные-графемы');
const rawKind = item('признаки-названия');
const prep = {
  'исходная-длина': ['потребовать-диапазон', length(v('вход')), 0, limit],
  'исходные-графемы': pad(eachIndex(symbolAt(v('вход'), v('исходная-длина')))),
  'виды-графем': {
    ...Object.fromEntries([...(russian + upper(russian))].map((letter) => [letter, 'R'])),
    ...Object.fromEntries([...(latin + upper(latin) + digits)].map((letter) => [letter, 'A'])),
    ' ': 'S', '-': 'S', '': 'N',
  },
  'признаки-названия': pad(eachIndex(prefer(optional(v('виды-графем'), raw), 'X'))),
  'строка-признаков': ['соединить', ' ', join(eachIndex(choose(
    either(eq(rawKind, 'R'), eq(rawKind, 'A')), 'W', '-',
  )))],
  'первый-знак': prefer(search(v('строка-признаков'), 'W'), limit + 1),
  'последний-знак': prefer(search(v('строка-признаков'), 'W', true), -1),
  'допустимое-название': both(
    present(search(['соединить', ' ', join(v('признаки-названия'))], 'R')),
    choose(present(search(['соединить', ' ', join(v('признаки-названия'))], 'X')), ['ложь'], ['истина']),
  ),
  'между-знаками': pad(eachIndex(both(
    less(v('первый-знак'), add(i, 1)), less(add(i, 1), v('последний-знак')),
  ))),
  'начала-разделителей': pad(eachIndex(both(eq(rawKind, 'S'),
    choose(eq(item('признаки-названия', 0), 'S'), ['ложь'], ['истина']),
  ))),
  название: join(eachIndex(choose(
    either(eq(rawKind, 'R'), eq(rawKind, 'A')), raw,
    choose(both(item('между-знаками'), item('начала-разделителей')), ' ', ''),
  ))),
};
const selector = add(
  choose(eq(record('класс', 0), 'consonant'), 2, 0),
  choose(eq(names ? item('классы-справа') : record('класс', 2), 'vowel'), 1, 0),
);
const matched = (caseCode, reverse) => ['найти-графемы', v('строка-регистров'),
  caseCode, reverse ? length(v('строка-регистров')) : 0, reverse ? -1 : 1];
const minEdge = (x, y) => less(prefer(key('первый-' + x), limit + 2), prefer(key('первый-' + y), limit + 2));
const maxEdge = (x, y) => less(prefer(key('последний-' + x), -1), prefer(key('последний-' + y), -1));

const outputForms = eachIndex(choose(
  present(item('номера-форм')), get(v('формы'), item('номера-форм'), record('знак'), item('регистры')), item('графемы'),
));
const bindings = {
  ...(names
    ? { индексы: indices, ...prep, длина: length(text) }
    : { длина: ['потребовать-диапазон', length(text), 0, limit], индексы: indices }),
  ...table('алфавит', alphabet),
  таблица: targets,
  ...table('формы', variants),
  графемы: pad(map(v('индексы'), 'индекс', selectSymbol)),
  коды: pad(map(v('индексы'), 'индекс', optional(v('алфавит-индексы'), item('графемы')))),
  распознавание: map(v('индексы'), 'индекс',
    choose(present(item('коды')), get(v('алфавит'), item('коды')), empty)),
  'число-отказов': ['сумма', map(v('распознавание'), 'запись', choose(present(v('запись')), 0, 1))],
  сведения: ['соединить-массивы', array(alphabet['']),
    map(v('распознавание'), 'запись', prefer(v('запись'), alphabet[''])), array(alphabet[''], ...(names ? [alphabet['']] : []))],
  // Первый проход снимает неоднозначность внутри строки по ближайшему правому регистру.
  'регистры-справа': pad(map(v('индексы'), 'индекс', choose(
    both(less(0, i), less(i, sub(n, 1))), record('регистр', 2), 'N',
  ))),
  'регистры-соседей': pad(map(v('индексы'), 'индекс', choose(
    both(eq(record('регистр'), 'u'), choose(eq(item('регистры-справа'), 'N'), ['ложь'], ['истина'])),
    choose(eq(item('регистры-справа'), 'l'), 'T', 'U'), record('регистр'),
  ))),
  // В серии из двух и более прописных каждая ячейка получает верхний регистр.
  'регистры-серий': map(v('индексы'), 'индекс', choose(
    both(canJoin(item('регистры-соседей')), near('регистры-соседей')), 'U', item('регистры-соседей'),
  )),
  'строка-регистров': ['соединить', ' ', join(v('регистры-серий'))],
  последовательность: Object.fromEntries(['U', 'T', 'l'].flatMap((code) => [
    ['первый-' + code, matched(code, false)], ['последний-' + code, matched(code, true)],
  ])),
  'регистр-края': choose(either(both(minEdge('U', 'T'), minEdge('U', 'l')),
    both(maxEdge('T', 'U'), maxEdge('l', 'U'))), 'U', 'T'),
  регистры: pad(map(v('регистры-серий'), 'код', choose(eq(v('код'), 'u'), v('регистр-края'), v('код')))),
  выборы: pad(map(v('индексы'), 'индекс', optional(v('таблица'), record('буква')))),
  ...(names ? {
    'парные-классы': Object.fromEntries(Object.entries(latinTypes).filter(([token]) => token.length === 2)),
    'соседи-справа': pad(eachIndex(['соединить', record('буква', 2), record('буква', 3)])),
    'классы-справа': pad(eachIndex(prefer(
      optional(v('парные-классы'), item('соседи-справа')), record('класс', 2),
    ))),
  } : {}),
  контексты: pad(map(v('индексы'), 'индекс', selector)),
  ячейки: pad(map(v('индексы'), 'индекс', choose(
    present(item('выборы')), get(item('выборы'), item('контексты')), empty,
  ))),
  'номера-форм': pad(map(v('индексы'), 'индекс', choose(
    present(item('ячейки')), get(v('формы-индексы'), item('ячейки')), empty,
  ))),
  результат: glyphs ? choose(get(v('вход'), 'братиславский'), outputForms,
    ['соединить-массивы', text, array('')]) : join(outputForms),
  ...(names ? {
    имя: join(eachIndex(choose(present(item('номера-форм')),
      get(v('формы'), item('номера-форм'), 0, 'l'),
      choose(eq(record('буква'), ' '), '-', record('буква')),
    ))),
  } : {}),
};

// Вход рендера — исходные графемы. Последняя пустая форма отмечает каретку после текста.
if (glyphs) {
  bindings.длина = ['потребовать-диапазон', ['длина', text], 0, limit];
  bindings.индексы = ['префиксные-суммы', map(text, 'графема', 1)];
  bindings.графемы = pad(['соединить-массивы', text, array('')]);
}

const definition = {
  схема: 'fum.определение-оператора.2',
  идентификатор: glyphs ? 'формы-русских-графем' : names ? 'вычислить-имя-карточки' : 'транслитерировать-русскую-строку',
  версия: 1,
  правила: [],
  определения: [],
  шаги: [{
    идентификатор: 'преобразовать-Cyrl-в-Latn',
    оператор: 'вычислить-JSON',
    аргументы: {
      граф: {
        схема: 'fuma.граф-JSON.2',
        числа: 'целые64-без-дробей',
        переменные: Object.entries(bindings).map(([имя, значение]) => ({ имя, значение })),
        результат: glyphs ? v('результат') : names
          ? choose(v('допустимое-название'),
            choose(less(length(v('имя')), 101),
              { имя: v('имя'), перевод: v('результат'), нормализовано: v('название') },
              { отказ: 'Недопустимое имя карточки' }),
            { отказ: 'Нужно русское название, допускаются обозначения платформ и цифры' })
          : choose(eq(v('число-отказов'), 0), v('результат'), { отказ: 'графема вне профиля' }),
      },
    },
  }],
};

process.stdout.write(JSON.stringify(definition) + '\n');
