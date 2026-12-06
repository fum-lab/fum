// Транспорт передаёт исходные строки по порциям и переносит между вызовами состояние FUMA.
import {spawnSync} from 'node:child_process';
import {readFileSync, writeFileSync} from 'node:fs';
import {fileURLToPath} from 'node:url';
import {join} from 'node:path';

const [runner, sourceDirectory, scratch, ...files] = process.argv.slice(2);
if (!runner || !sourceDirectory || !scratch || files.length === 0) throw new Error('Нужны интерпретатор, каталоги и имена XML');
const definition = fileURLToPath(new URL('./выбор.json', import.meta.url));
const manifest = JSON.parse(readFileSync(new URL('./источники.json', import.meta.url), 'utf8'));
const batchSize = manifest['строк-в-порции'];
const decoder = new TextDecoder('utf-8', {fatal: true, ignoreBOM: true});
const events = [];
for (const file of files) {
  const rows = decoder.decode(readFileSync(join(sourceDirectory, file))).split(/\r?\n/)
    .map((text, index) => ({текст: text.replace(/^[\t ]+|[\t ]+$/g, ''), адрес: index + 1}))
    .filter(row => row.текст !== '');
  let state = {путь: '', комментарий: false};
  for (let offset = 0; offset < rows.length; offset += batchSize) {
    const input = {
      файл: file, состояние: state, строки: rows.slice(offset, offset + batchSize),
    };
    const request = join(scratch, 'порция.json');
    writeFileSync(request, JSON.stringify([JSON.stringify(input)]));
    const process = spawnSync(runner, ['FUMA', definition, request, '1'], {
      encoding: 'utf8', maxBuffer: 8 * 1024 * 1024,
    });
    if (process.error) throw process.error;
    if (process.status !== 0) throw new Error(process.stderr);
    const [result] = JSON.parse(process.stdout).результаты;
    if (result.ошибка) throw new Error(`${file}:${offset + 1}: ${result.ошибка}`);
    const value = JSON.parse(result.наблюдение.результат.значение);
    state = value.состояние;
    for (const event of value.события) {
      if (event === null) continue;
      const record = {файл: file, ...event};
      if (event.отказ) throw new Error(JSON.stringify(record));
      events.push(record);
    }
  }
  if (state.путь !== '' || state.комментарий) throw new Error(`${file}: незавершённая разметка`);
}
process.stdout.write(JSON.stringify(events) + '\n');
