// Генерирует определения FUMA. Арифметика над входными байтами выполняется графом.
const op = (name, ...args) => [name, ...args];
const argument = op('переменная', 'вход');
const v = name => op('переменная', name);
const at = (value, key) => op('путь', value, key);
const optional = (value, key) => op('путь-или-null', value, key);
const eq = (a, b) => op('равно', a, b);
const lt = (a, b) => op('меньше', a, b);
const choose = (condition, yes, no) => op('если', condition, yes, no);
const nil = op('null');
const present = value => op('не-null', value);
const or = (a, b) => choose(a, op('истина'), b);
const and = (a, b) => choose(a, b, op('ложь'));
const add = (a, b) => op('сложить', a, b);
const array = (...items) => op('массив', ...items);
const map = (source, name, body) => op('отобразить', source, name, body);
const graph = (bindings, result) => ({
  схема: 'fuma.граф-JSON.2',
  числа: 'целые64-без-дробей',
  переменные: Object.entries(bindings).map(([имя, значение]) => ({имя, значение})),
  результат: result,
});

const maxBytes = 64;
const reject = (code, offset = nil) => ({отказ: code, смещение: offset});
const raw = offset => optional(v('байты'), offset);
const byte = offset => choose(present(raw(offset)), raw(offset), -1);
const nominal = value => choose(lt(value, 192), 0,
  choose(lt(value, 224), 2, choose(lt(value, 240), 3, choose(lt(value, 248), 4, 0))));
const continuation = value => and(lt(127, value), lt(value, 192));
const i = v('смещение');
const lead = v('начальный');
const width = v('ширина');
const requiredError = step => {
  const offset = add(i, step);
  const next = v('следующий-' + step);
  return choose(lt(step, width),
    choose(lt(offset, v('длина')),
      choose(continuation(next), nil, reject('неверное-продолжение', offset)),
      reject('обрыв', i)), nil);
};
const first = (values, fallback) =>
  values.reduceRight((rest, value) => choose(present(value), value, rest), fallback);
const minScalar = choose(eq(width, 2), 128, choose(eq(width, 3), 2048, 65536));
const codepoint = v('скаляр');
const semantic = choose(lt(codepoint, minScalar), reject('избыточное-кодирование', i),
  choose(and(lt(55295, codepoint), lt(codepoint, 57344)), reject('суррогат', i),
    choose(lt(1114111, codepoint), reject('выше-U+10FFFF', i),
      {скаляр: array(codepoint, i, width)})));
const previous = [1, 2, 3];
const covered = previous.map(step => lt(step, nominal(v('предыдущий-' + step)))).reduce(or);

const scan = {
  идентификатор: 'декодировать-позицию-UTF-8',
  версия: 1,
  вход: 'объект',
  выход: 'объект',
  граф: graph({
    байты: at(argument, 'байты'),
    длина: at(argument, 'длина'),
    смещение: at(argument, 'смещение'),
    начальный: byte(i),
    ширина: nominal(lead),
    'следующий-1': byte(add(i, 1)),
    'следующий-2': byte(add(i, 2)),
    'следующий-3': byte(add(i, 3)),
    'часть-0': op('побитовое-и', lead, choose(eq(width, 2), 31, choose(eq(width, 3), 15, 7))),
    ...Object.fromEntries([1, 2, 3].map(step => {
      const prefix = v('часть-' + (step - 1));
      return ['часть-' + step, choose(lt(step, width),
        add(op('умножить', prefix, 64), op('побитовое-и', v('следующий-' + step), 63)),
        prefix)];
    })),
    скаляр: v('часть-3'),
    'ошибка-1': requiredError(1),
    'ошибка-2': requiredError(2),
    'ошибка-3': requiredError(3),
    ...Object.fromEntries(previous.map(step => ['предыдущий-' + step, byte(add(i, -step))])),
    'покрыто': covered,
    'проверка-скаляра': semantic,
    'проверка-последовательности': first(
      [v('ошибка-1'), v('ошибка-2'), v('ошибка-3')], v('проверка-скаляра')),
  }, choose(or(lt(lead, 0), lt(255, lead)), reject('не-байт', i),
    choose(lt(lead, 128), {скаляр: array(lead, i, 1)},
      choose(continuation(lead), choose(v('покрыто'), {}, reject('лишнее-продолжение', i)),
        choose(eq(width, 0), reject('неверный-начальный-байт', i),
          v('проверка-последовательности')))))),
};

const bytes = v('байты');
const length = v('длина');
const count = op('длина', bytes);
const collection = v('позиции');
const value = v('запись');
const index = v('номер');
const scalars = v('скаляры');
const containsError = record => present(optional(record, 'отказ'));
const collect = source => op('соединить-массивы', ...Array.from({length: maxBytes}, (_, offset) =>
  first([optional(source, offset)], array())));
const errors = v('префикс-ошибок');
const positions = op('префиксные-суммы', map(bytes, 'байт', 1));
const firstError = op('сумма', map(v('номера'), 'номер',
  choose(lt(index, length), choose(eq(at(errors, add(index, 1)), 0), 1, 0), 0)));
const name = 'строка-FUMOS-из-UTF-8';
const accepted = {байты: bytes, длина: length, скаляры: collect(scalars)};
const goodLength = and(eq(length, count), lt(length, maxBytes + 1));
const program = {
  схема: 'fum.определение-оператора.2',
  идентификатор: name,
  версия: 1,
  правила: [],
  определения: [scan],
  шаги: [{
    идентификатор: name,
    оператор: 'вычислить-JSON',
    аргументы: {граф: graph({
      байты: at(argument, 'байты'),
      длина: at(argument, 'длина'),
      номера: choose(goodLength, positions, array()),
      позиции: map(v('номера'), 'номер',
        choose(lt(v('номер'), length), op('вызвать', 'позиция', scan.идентификатор, 1,
          {байты: bytes, длина: length, смещение: index}), {})),
      'префикс-ошибок': op('префиксные-суммы', map(collection, 'запись', choose(containsError(value), 1, 0))),
      'первый-отказ': firstError,
      скаляры: map(collection, 'запись',
        choose(present(optional(value, 'скаляр')), array(at(value, 'скаляр')), array())),
    }, choose(eq(length, count),
      choose(lt(maxBytes, length), reject('предел'),
        choose(lt(v('первый-отказ'), length), at(collection, v('первый-отказ')), accepted)),
      reject('длина')))},
  }],
};
process.stdout.write(JSON.stringify(program) + '\n');
