import {and, at, choose, eq, len, or, present, program, slice, v} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const text = v('строка');
const body = v('значение');
const opener = v('открытие');
const closer = v('закрытие');
const alias = v('псевдоним');
const size = len(text);
const find = (value, pattern) => ['найти-графемы', value, pattern, len(value), -1];
const rejected = code => ({отказ: code});
const leaf = (name, attributes = '') => ['<' + name + attributes + '>', '</' + name + '>'];
const known = {
  'система': leaf('defaultNumberingSystem'),
  'группировка': leaf('minimumGroupingDigits'),
  'десятичный': leaf('decimal'),
  'разделитель': leaf('group'),
  'шаблон': leaf('pattern'),
};
for (const count of ['one', 'few', 'many', 'other']) {
  known['единица-' + count] = leaf('unitPattern', ' count="' + count + '"');
  known['правило-' + count] = leaf('pluralRule', ' count="' + count + '"');
}

const bindings = {
  строка: at(v('вход'), 'строка'),
  вид: at(v('вход'), 'вид'),
  'известные': known,
  шаблон: ['путь-или-null', v('известные'), v('вид')],
  псевдоним: '<alias source="locale" path="../symbols[@numberSystem=\'latn\']"/>',
  открытие: choose(present(v('шаблон')), at(v('шаблон'), 0), ''),
  закрытие: choose(present(v('шаблон')), at(v('шаблон'), 1), ''),
  'достаточно': ['меньше', ['сложить', len(opener), len(closer)], size],
  'конец-значения': choose(v('достаточно'), ['вычесть', size, len(closer)], 0),
  'форма': choose(v('достаточно'),
    and(eq(slice(text, 0, len(opener)), opener),
      eq(slice(text, v('конец-значения'), size), closer)), ['ложь']),
  'значение': choose(v('форма'), slice(text, len(opener), v('конец-значения')), ''),
  'вложенная-разметка': or(present(find(body, '<')), present(find(body, '>'))),
  'значение-или-отказ': choose(present(find(body, '&')), rejected('сущность'),
    choose(v('вложенная-разметка'), rejected('вложенная-разметка'), {значение: body})),
  'декларация': choose(['меньше', 1, size], or(eq(slice(text, 0, 2), '<!'), eq(slice(text, 0, 2), '<?')), ['ложь']),
  'разбор-поля': choose(present(v('шаблон')),
    choose(v('форма'), v('значение-или-отказ'), rejected('форма-поля')), rejected('поле')),
  'разбор-псевдонима': choose(eq(text, alias),
    {значение: 'latn'}, rejected('псевдоним')),
};
for (const [key, parts] of Object.entries(known)) {
  known[key] = ['массив', ...parts];
}
const result = choose(v('декларация'), rejected('декларация'),
  choose(eq(v('вид'), 'псевдоним'), v('разбор-псевдонима'), v('разбор-поля')));
process.stdout.write(JSON.stringify(program('прочитать-поле-LDML', [], bindings, result)) + '\n');
