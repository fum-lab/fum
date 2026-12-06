import {add, at, choose, eq, lt, map, present, program, v} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const input = v('вход');
const events = v('события');
const entry = v('событие');
const prefix = v('префикс');
const indices = v('номера');
const size = v('число');
const error = (code, addresses) => ({
  отказ: code,
  файл: at(input, 'файл'),
  вид: at(input, 'вид'),
  ожидается: at(input, 'родители'),
  фактически: addresses,
});
const addresses = map(events, 'событие', {путь: at(entry, 'путь'), смещение: at(entry, 'смещение')});
const bindings = {
  события: at(input, 'события'),
  номера: ['префиксные-суммы', map(events, 'событие', 1)],
  префикс: ['префиксные-суммы', map(events, 'событие', choose(present(at(entry, 'выбор')), 1, 0))],
  число: ['длина', events],
  совпадения: at(prefix, size),
  'первый': ['сумма', map(indices, 'номер',
    choose(lt(v('номер'), size), choose(eq(at(prefix, add(v('номер'), 1)), 0), 1, 0), 0))],
};
const matched = at(events, v('первый'));
const result = choose(eq(v('совпадения'), 1), {
  вид: at(input, 'вид'), строка: at(matched, 'текст'),
  адрес: {файл: at(input, 'файл'), смещение: at(matched, 'смещение'), путь: at(matched, 'путь')},
}, choose(eq(v('совпадения'), 0),
  choose(eq(size, 0), error('нет-поля', addresses), error('неверный-родитель', addresses)),
  error('повтор-поля', addresses)));
process.stdout.write(JSON.stringify(program('разрешить-структурный-путь-LDML', [], bindings, result)) + '\n');
