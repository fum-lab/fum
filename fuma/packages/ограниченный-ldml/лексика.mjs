import {readFileSync} from 'node:fs';
import {add, and, array, at, call, choose, coalesce, definition, eq, len, lt, nil, no, or,
  present, program, slice, sub, v, yes} from
  '../../../Приложения/FUMA/Операторы/Лингвистика/Морфология/выражения.mjs';

const config = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const batchSize = config['токенов-в-порции'];
const input = v('вход');
const window = v('окно');
const position = v('позиция');
const begin = v('начало');
const end = v('граница');
const firstEnd = v('конец-тега');
const next = v('следующая-метка');
const scan = (needle, from) => ['найти-графемы', window, needle, from, 1];
const byte = index => choose(lt(index, end), slice(window, index, add(index, 1)), '');
const starts = (index, marker) => choose(lt(end, add(index, marker.length)), no,
  eq(slice(window, index, add(index, marker.length)), marker));
const ending = marker => choose(lt(firstEnd, marker.length), no,
  eq(slice(window, sub(firstEnd, marker.length), firstEnd), marker));
const advance = (cursor, span = nil) => ({позиция: cursor, метка: span, стоп: no});
const pause = (cursor, reason = nil) => ({позиция: cursor, метка: nil, стоп: yes, отказ: reason});
const need = choose(v('конец'), pause(begin, 'обрыв-XML'), pause(begin));
const single = advance(firstEnd, array(begin, firstEnd));
const pair = advance(v('конец-закрытия'), array(begin, firstEnd, next, v('конец-закрытия')));

const lexer = definition('следующая-метка-LDML', {
  окно: at(input, 'окно'),
  позиция: at(input, 'позиция'),
  конец: at(input, 'конец'),
  граница: len(window),
  'открытие': choose(eq(byte(position), '<'), position, scan('<', position)),
  начало: coalesce(v('открытие'), end),
  'пустой-префикс': eq(slice(window, position, begin), slice(' '.repeat(config['байтов-в-окне']), 0, sub(begin, position))),
  'комментарий': starts(begin, '<!--'),
  'граница-комментария': choose(v('комментарий'), scan('-->', add(begin, 3)), nil),
  'граница-тега': choose(and(present(v('открытие')), eq(v('комментарий'), no)), scan('>', begin), nil),
  'конец-тега': choose(present(v('граница-тега')), add(v('граница-тега'), 1), end),
  'тип': byte(add(begin, 1)),
  'особая-метка': or(eq(v('тип'), '!'), or(eq(v('тип'), '?'), eq(v('тип'), '/'))),
  'одиночная-метка': or(v('особая-метка'), ending('/>')),
  'следующая-метка': choose(and(present(v('граница-тега')), eq(v('одиночная-метка'), no)),
    scan('<', v('граница-тега')), nil),
  'следующая-закрывает': choose(present(next), eq(byte(add(next, 1)), '/'), no),
  'граница-закрытия': choose(v('следующая-закрывает'), scan('>', next), nil),
  'конец-закрытия': choose(present(v('граница-закрытия')), add(v('граница-закрытия'), 1), end),
  'после-открытия': choose(present(next),
    choose(lt(add(next, 1), end),
      choose(v('следующая-закрывает'), choose(present(v('граница-закрытия')), pair, need), single),
      need), choose(v('конец'), single, need)),
  'метка-или-обрыв': choose(present(v('граница-тега')),
    choose(v('одиночная-метка'), single, v('после-открытия')), need),
  'сканирование': choose(v('комментарий'),
    choose(present(v('граница-комментария')), advance(add(v('граница-комментария'), 3)), need),
    v('метка-или-обрыв')),
}, choose(v('пустой-префикс'), choose(present(v('открытие')), v('сканирование'), pause(end)),
  pause(position, 'текст-вне-листа')));

const states = {};
for (let index = 0; index < batchSize; ++index) {
  const state = v('ход-' + (index - 1));
  const run = cursor => call('метка-' + index, lexer.идентификатор,
    {окно: at(input, 'окно'), позиция: cursor, конец: at(input, 'конец')});
  states['ход-' + index] = index === 0 ? run(0) : choose(at(state, 'стоп'),
    pause(at(state, 'позиция'), ['путь-или-null', state, 'отказ']), run(at(state, 'позиция')));
}
const last = v('ход-' + (batchSize - 1));
process.stdout.write(JSON.stringify(program('выделить-метки-LDML', [lexer], states, {
  метки: array(...Array.from({length: batchSize}, (_, index) => at(v('ход-' + index), 'метка'))),
  продвижение: at(last, 'позиция'),
  отказ: ['путь-или-null', last, 'отказ'],
})) + '\n');
