import {and, at, cat, choose, eq, find, len, lt, or, present, program, slice, sub, v} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const data = v('поля');
const field = (file, key) => at(data, file + ':' + key);
const root = key => field('main/root.xml', key);
const russian = key => field('main/ru.xml', key);
const inherit = key => choose(eq(russian(key), '↑↑↑'), root(key), russian(key));
const div = (value, n) => ['разделить-неотрицательные-вниз', value, n];
const mod = (value, n) => sub(value, ['умножить', div(value, n), n]);
const toString = value => ['в-строку', value];
const between = (value, low, high) => and(lt(low - 1, value), lt(value, high + 1));
const ruleSpecs = {
  one: 'v = 0 and i % 10 = 1 and i % 100 != 11',
  few: 'v = 0 and i % 10 = 2..4 and i % 100 != 12..14',
  many: 'v = 0 and i % 10 = 0 or v = 0 and i % 10 = 5..9 or v = 0 and i % 100 = 11..14',
  other: '   ',
};
const verifiedRules = Object.entries(ruleSpecs).map(([category, spec]) => {
  const rule = field('supplemental/plurals.xml', 'правило-' + category);
  const position = find(rule, '@');
  return ['проверка-' + category, choose(present(position),
    eq(slice(rule, 0, position), category === 'other' ? spec : spec + ' '), ['ложь'])];
});

const integer = v('целое');
const fraction = v('десятая');
const last = v('остаток10');
const twoLast = v('остаток100');
const category = v('категория');
const block = v('хвост');
const units = ['one', 'few', 'many', 'other'];
const bindings = {
  поля: at(v('вход'), 'поля'),
  целое: at(v('вход'), 'целое'),
  десятая: at(v('вход'), 'десятая'),
  'границы-числа': and(between(integer, 0, 999999), choose(present(fraction), between(fraction, 1, 9), ['истина'])),
  система: inherit('система'),
  группировка: inherit('группировка'),
  шаблон: inherit('шаблон'),
  десятичный: inherit('десятичный'),
  разделитель: inherit('разделитель'),
  псевдоним: root('псевдоним'),
  ...Object.fromEntries(verifiedRules),
  'правила-подходят': verifiedRules.map(([key]) => v(key)).reduce(and),
  'профиль-подходит': [
    eq(v('система'), 'latn'), eq(v('группировка'), '1'), eq(v('псевдоним'), v('система')),
    eq(v('шаблон'), '#,##0.###'), v('правила-подходят'),
  ].reduce(and),
  остаток10: choose(v('границы-числа'), mod(integer, 10), 0),
  остаток100: choose(v('границы-числа'), mod(integer, 100), 0),
  хвост: choose(v('границы-числа'), mod(integer, 1000), 0),
  категория: choose(present(fraction), 'other',
    choose(and(eq(last, 1), ['если', eq(twoLast, 11), ['ложь'], ['истина']]), 'one',
      choose(and(between(last, 2, 4), choose(between(twoLast, 12, 14), ['ложь'], ['истина'])), 'few',
        choose(or(eq(last, 0), or(between(last, 5, 9), between(twoLast, 11, 14))), 'many', 'other')))),
  'число-с-группами': choose(v('границы-числа'), choose(lt(integer, 1000), toString(integer),
    cat(toString(div(integer, 1000)), v('разделитель'),
      choose(lt(block, 10), '00', choose(lt(block, 100), '0', '')), toString(block))), ''),
  'число': choose(and(v('границы-числа'), present(fraction)),
    cat(v('число-с-группами'), v('десятичный'), toString(fraction)), v('число-с-группами')),
  'единицы': Object.fromEntries(units.map(key => [key, choose(eq(russian('единица-' + key), '↑↑↑'),
    root('единица-other'), russian('единица-' + key))])),
  единица: at(v('единицы'), category),
  'форма-единицы': choose(lt(3, len(v('единица'))), eq(slice(v('единица'), 0, 3), '{0}'), ['ложь']),
};
const result = choose(v('границы-числа'),
  choose(and(v('профиль-подходит'), v('форма-единицы')), {
    категория: category,
    число: v('число'),
    подпись: cat(v('число'), slice(v('единица'), 3, len(v('единица')))),
    индекс: {
      система: v('система'), шаблон: v('шаблон'), группировка: v('группировка'),
      псевдоним: v('псевдоним'), десятичный: v('десятичный'), разделитель: v('разделитель'),
      единицы: v('единицы'),
    },
  }, {отказ: 'профиль-LDML'}),
  {отказ: 'предел-числа'});
process.stdout.write(JSON.stringify(program('подпись-часов-ru-CLDR', [], bindings, result)) + '\n');
