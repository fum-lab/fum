import {
  add, at, choose, eq, len, lt, program, v,
} from '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const read = (...path) => at(v('вход'), ...path);
const currentScene = v('редакция-холста');
const currentRequest = v('редакция-запроса');
const base = v('основание');
const request = v('запрос');
const address = v('адрес');
const format = v('формат');
const max = add(['умножить', 2147483648, 4294967295], 2147483647);

const checks = [
  [lt(currentRequest, 0), 'неверная-редакция-запроса'],
  [lt(currentScene, 0), 'неверная-редакция-холста'],
  [lt(request, currentRequest), 'устаревший-запрос'],
  [lt(currentRequest, request), 'неизвестный-запрос'],
  [choose(eq(base, currentScene), ['ложь'], ['истина']), 'расхождение-редакции-холста'],
  [eq(currentScene, max), 'переполнение-редакции'],
  [eq(len(address), 0), 'пустой-адрес-ресурса'],
  [eq(len(format), 0), 'пустой-формат-ресурса'],
];

const result = checks.reduceRight((accepted, [condition, refusal]) =>
  choose(condition, {отказ: refusal}, accepted), {
    редакция: add(currentScene, 1),
    основание: base,
    запрос: request,
    ресурс: {адрес: address, формат: format},
  });

process.stdout.write(JSON.stringify(program('принять-результат-холста', [], {
  'редакция-холста': read('текущаяРедакцияХолста'),
  'редакция-запроса': read('текущаяРедакцияЗапроса'),
  основание: read('предложение', 'основание'),
  запрос: read('предложение', 'запрос'),
  адрес: read('предложение', 'ресурс', 'адрес'),
  формат: read('предложение', 'ресурс', 'формат'),
}, result), null, 2) + '\n');
