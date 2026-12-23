import { readFileSync, readSync, writeFileSync, unlinkSync, mkdtempSync, rmdirSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { tmpdir } from 'node:os';

const output = 17 * 4096;
const diskBytes = output * 2;
export function request(bytes, context) {
  if (bytes.length > 65537) throw new Error('Превышен размер входа HTTP');
  const disk = Buffer.alloc(diskBytes);
  disk.write(context ? 'FHI2' : 'FHI1');
  if (context) {
    if (context.length !== 6 || !context.every(Number.isSafeInteger)) throw new Error('Нет контекста ответа');
    context.forEach((value, i) => disk.writeUInt32LE(value, output - 24 + 4 * i));
  }
  disk.writeUInt32LE(bytes.length, 4);
  bytes.copy(disk, 8);
  return disk;
}

export function titleRequest(bytes) {
  const disk = request(bytes);
  disk.write('FHI3');
  return disk;
}

export function outgoing(host, path) {
  const name = Buffer.from(host), target = Buffer.from(path);
  if (name.length + target.length > output - 12) throw new Error('Слишком длинный адрес HTTP');
  const disk = Buffer.alloc(diskBytes);
  disk.write('FHQ1');
  disk.writeUInt32LE(name.length, 4);
  disk.writeUInt32LE(target.length, 8);
  name.copy(disk, 12);
  target.copy(disk, 12 + name.length);
  return disk;
}

export function htmlInput(bytes) {
  if (bytes.length > 65536) throw new Error('Превышен размер HTML');
  const disk = Buffer.alloc(diskBytes);
  disk.write('FHD1');
  disk.writeUInt32LE(bytes.length, 4);
  bytes.copy(disk, 8);
  return disk;
}

export function titleInput(blocks) {
  const disk = Buffer.alloc(diskBytes);
  disk.write('FHT1');
  disk.writeUInt32LE(blocks.length, 4);
  let at = 8;
  for (const block of blocks) {
    if (!Array.isArray(block) || block.length > 65 || at >= output) throw new Error('Недопустимый блок HTML');
    disk[at++] = block.length;
    for (const pair of block) {
      if (!Array.isArray(pair) || pair.length !== 2) throw new Error('Нужна пара HTML');
      for (const part of pair) {
        if (typeof part !== 'string') throw new Error('Нужна строка HTML');
        const n = Buffer.byteLength(part);
        if (n > 65535 || at + 2 + n > output) throw new Error('Превышен размер меток HTML');
        disk.writeUInt16LE(n, at);
        at += 2;
        at += disk.write(part, at);
      }
    }
  }
  return disk;
}

export function response(before, after) {
  if (after.length !== before.length || !after.subarray(0, output).equals(before.subarray(0, output)))
    throw new Error('Изменён вход HTTP');
  const page = after.subarray(output);
  const utf8 = new TextDecoder('utf-8', { fatal: true, ignoreBOM: true });
  function titleResult(page) {
    const mode = page.readUInt32LE(4), size = page.readUInt32LE(8);
    const end = 12 + (size ? size - 1 : 0);
    if (!page.subarray(0, 4).equals(Buffer.from('FHR1')) || mode > 4 || (size && mode !== 4) ||
        end > page.length || page.subarray(end).some(x => x)) throw new Error('Некорректный результат HTML');
    return [mode, size ? [utf8.decode(page.subarray(12, end))] : []];
  }
  const kind = before.toString('latin1', 0, 4);
  if (kind === 'FHT1' || kind === 'FHD1') return titleResult(page);
  if (kind === 'FHI3') {
    if (page.toString('latin1', 0, 4) !== 'FHO3') throw new Error('Нет результата HTTP с заголовком');
    const code = page.readUInt32LE(4), status = page.readUInt32LE(8);
    if (code) throw new Error('Отказ FUMOS HTTP ' + code);
    if (status < 100 || status > 599 || (status !== 200 && page.subarray(12).some(x => x)))
      throw new Error('Неверный результат HTTP с заголовком');
    return [status, status === 200 ? titleResult(page.subarray(12))[1] : []];
  }
  if (before.subarray(0, 4).equals(Buffer.from('FHQ1'))) {
    const n = page.readUInt32LE(4);
    if (!page.subarray(0, 4).equals(Buffer.from('FHS1')) || n > 4088 || page.subarray(8 + n).some(x => x))
      throw new Error('Некорректная страница запроса HTTP');
    return utf8.decode(page.subarray(8, 8 + n));
  }
  const observe = before.subarray(0, 4).equals(Buffer.from('FHI2'));
  if (!page.subarray(0, 4).equals(Buffer.from(observe ? 'FHO2' : 'FHO1')) || page.subarray(observe ? 56 : 20).some(x => x))
    throw new Error('Некорректная страница результата HTTP');
  const code = page.readUInt32LE(4);
  if (code) throw new Error('Отказ FUMOS HTTP ' + code);
  const size = before.readUInt32LE(4), status = page.readUInt32LE(8);
  const offset = page.readUInt32LE(12), length = page.readUInt32LE(16);
  if (!status || status > offset || offset + length !== size)
    throw new Error('Недопустимый срез HTTP');
  const lines = length ? utf8.decode(before.subarray(8 + offset, 8 + size)).split('\n') : [];
  if (!observe) return [utf8.decode(before.subarray(8, 8 + status)), lines];
  const [http, action, count, id, seq, saved, index, start, n] =
    Array.from({length: 9}, (_, i) => page.readUInt32LE(20 + 4 * i));
  if (http < 100 || http > 599 || action > 3) throw new Error('Неизвестный результат HTTP');
  if (!count && !page.subarray(32).some(x => x)) return [http, lines, [action, []]];
  if (count !== 5 || saved !== http || start < offset || start + n > size ||
      id !== before.readUInt32LE(output - 24) || seq !== before.readUInt32LE(output - 20) ||
      index !== before.readUInt32LE(output - 4)) throw new Error('Неверная запись ответа');
  const value = utf8.decode(before.subarray(8 + start, 8 + start + n));
  if (lines[index] !== value) throw new Error('Подменена строка ответа');
  return [http, lines, [action, [id, seq, saved, index, value]]];
}

function incoming(mode) {
  if (mode === '--заголовок') {
    const data = readFileSync(0, 'utf8').trim();
    return titleInput(data ? data.split('\n').map(line => JSON.parse(line)) : []);
  }
  const bytes = Buffer.alloc(65537);
  let length = 0;
  while (length < bytes.length) {
    const n = readSync(0, bytes, length, bytes.length - length);
    if (!n) break;
    length += n;
  }
  if (mode === '--html') return htmlInput(bytes.subarray(0, length));
  if (mode === '--http-title') return titleRequest(bytes.subarray(0, length));
  return request(bytes.subarray(0, length), mode ? [1,1,1,1,1,0] : undefined);
}

function run(vz, image, mode, host, target) {
  const disk = mode === '--запрос-http' ? outgoing(host, target) : incoming(mode);
  const root = mkdtempSync(join(tmpdir(), 'fum-http-'));
  const path = join(root, 'reply.raw');
  try {
    writeFileSync(path, disk, { flag: 'wx', mode: 0o600 });
    try {
      const guest = spawnSync(vz, ['--проверить-arm64', image, path, '--запись'],
        { timeout: 8000, killSignal: 'SIGKILL', encoding: 'utf8', stdio: ['ignore', 'pipe', 'inherit'] });
      if (guest.error) throw guest.error;
      if (guest.status !== 0 || guest.stdout !== 'FUMA:VZ:PSCI:OFF\n')
        throw new Error('Нет подтверждения остановки Apple VM');
      return response(disk, readFileSync(path));
    } finally { unlinkSync(path); }
  } finally { rmdirSync(root); }
}

if (import.meta.main) {
  try {
    if (process.argv.length !== 4 && !(process.argv.length === 5 && ['--наблюдение', '--заголовок', '--html', '--http-title'].includes(process.argv[4])) &&
        !(process.argv.length === 7 && process.argv[4] === '--запрос-http'))
      throw new Error('Укажите vz и образ FUMOS');
    process.stdout.write(JSON.stringify(run(...process.argv.slice(2))) + '\n');
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
