// Транспорт передаёт окна байтов и переносит между вызовами состояние FUMA.
import {spawnSync} from 'node:child_process';
import {readFileSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';

const [runner, sourceDirectory, scratch, ...files] = process.argv.slice(2);
if (!runner || !sourceDirectory || !scratch || files.length === 0) throw new Error('Нужны интерпретатор, каталоги и имена XML');
const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const windowBytes = manifest['байтов-в-окне'];
const decoder = new TextDecoder('utf-8', {fatal: true, ignoreBOM: true});
// Один байт занимает ровно одну графему транспорта. XML-пробелы эквивалентны
// только для измерения границ. Исходные байты извлекаются по ответу FUMA.
const alphabet = Array.from({length: 256}, (_, byte) => {
  if ([9, 10, 13].includes(byte)) return ' ';
  return String.fromCodePoint(byte >= 32 && byte < 127 ? byte : 0xe000 + byte);
});
const request = join(scratch, 'порция.json');
function call(graph, input) {
  const definition = fileURLToPath(new URL(graph + '.json', import.meta.url));
  writeFileSync(request, JSON.stringify([JSON.stringify(input)]));
  const execution = spawnSync(runner, ['FUMA', definition, request, '1'], {
    encoding: 'utf8', maxBuffer: 8 * 1024 * 1024,
  });
  if (execution.error) throw execution.error;
  if (execution.status !== 0) throw new Error(execution.stderr);
  const [result] = JSON.parse(execution.stdout).результаты;
  if (result.ошибка) throw new Error(`${graph}: ${result.ошибка}`);
  return JSON.parse(result.наблюдение.результат.значение);
}
const refusal = (file, event) => {
  process.stderr.write(JSON.stringify({файл: file, ...event}) + '\n');
  process.exit(1);
};
const events = [];
for (const file of files) {
  const bytes = readFileSync(join(sourceDirectory, file));
  let stack = '';
  let offset = 0;
  while (offset < bytes.length) {
    const end = Math.min(offset + windowBytes, bytes.length);
    const window = Array.from(bytes.subarray(offset, end), byte => alphabet[byte]).join('');
    const scanned = call('лексика', {окно: window, конец: end === bytes.length});
    const decode = (from, to) => decoder.decode(bytes.subarray(offset + from, offset + to));
    const tag = (from, to) => {
      const text = decode(from, to);
      return {текст: text, знаки: Array.from(text)};
    };
    const tokens = scanned.метки.filter(span => span !== null).map(([from, openingEnd, closing, to]) => ({
      начало: tag(from, openingEnd),
      конец: closing === undefined ? null : tag(closing, to),
      тело: closing === undefined ? '' : decode(openingEnd, closing),
      смещение: offset + from,
      'адрес-закрытия': closing === undefined ? null : offset + closing,
    }));
    if (tokens.length !== 0) {
      const result = call('выбор', {файл: file, токены: tokens, путь: stack});
      stack = result.путь;
      for (const event of result.события) {
        if (event === null) continue;
        if (event.отказ) refusal(file, event);
        events.push({файл: file, ...event});
      }
    }
    if (scanned.отказ) refusal(file, {
      отказ: scanned.отказ, смещение: offset + scanned.продвижение, путь: stack,
    });
    if (scanned.продвижение === 0) refusal(file, {
      отказ: 'предел-токена', смещение: offset, путь: stack,
    });
    offset += scanned.продвижение;
  }
  if (stack !== '') refusal(file, {отказ: 'обрыв-XML', смещение: offset, путь: stack});
}
process.stdout.write(JSON.stringify(events) + '\n');
