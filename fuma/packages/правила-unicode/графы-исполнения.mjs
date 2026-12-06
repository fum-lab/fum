export {add, and, array, at, call, cat, choose, coalesce, definition, eq, lt, map, nil, no, optional,
  or, present, program, sub, v, yes} from '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';
import {add, and, array, at, call, choose, definition, eq, lt, map, no, optional, present, sub, v,
  yes} from '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

export const input = v('вход');
export const get = name => at(input, name);
export const count = source => ['длина', source];
export const sum = source => ['сумма', source];
export const prefix = source => ['префиксные-суммы', source];
export const indices = source => prefix(map(source, 'элемент', 1));
export const not = expression => choose(expression, no, yes);
export const div = (value, divisor) => ['разделить-неотрицательные-вниз', value, divisor];
export const mod = (value, divisor) => sub(value, ['умножить', div(value, divisor), divisor]);
export const digit = value => ['в-строку', value];
export const chars = (source, key, expression) => ['соединить-строки', '', map(source, key, expression)];
export const backward = (source, text, from) => ['найти-графемы', source, text, from, -1];
export const positionsUpTo = (size, callback) => Array.from({length: size}, (_, index) => callback(index));
export const intervalContains = (point, interval) => and(lt(sub(at(interval, 0), 1), point),
  lt(point, add(at(interval, 1), 1)));
export const isScalar = point => and(lt(-1, point), and(lt(point, 0x110000),
  not(and(lt(0xd7ff, point), lt(point, 0xe000)))));
export const utf8Width = point => choose(lt(point, 0x80), 1,
  choose(lt(point, 0x800), 2, choose(lt(point, 0x10000), 3, 4)));
export const refusal = (code, index) => ({отказ:code, индекс:index});
export const nonNullArray = (source, lower, count) => ['соединить-массивы',
  ...positionsUpTo(count, index => choose(present(optional(source, lower + index)),
    array(at(source, lower + index)), array()))];

export const matchesInterval = definition('сопоставить-интервал-скаляра', {
  скаляр: get('скаляр'),
  интервал: get('интервал'),
}, {
  значение: choose(intervalContains(v('скаляр'), v('интервал')), at(v('интервал'), 2), 0),
});
export const valueOf = (site, ranges, point) => sum(map(ranges, 'интервал',
  at(call(site, matchesInterval.идентификатор, {скаляр:point, интервал:v('интервал')}), 'значение')));
export const equalsAny = (expression, values) => values.reduceRight(
  (rest, value) => choose(eq(expression, value), yes, rest), no);
