import { readFileSync, readSync, writeFileSync, unlinkSync, mkdtempSync, rmdirSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { join } from 'node:path';
import { tmpdir } from 'node:os';

const output = 17 * 4096;
export function request(bytes) {
  if (bytes.length > 65537) throw new Error('Превышен размер входа HTTP');
  const disk = Buffer.alloc(output + 4096);
  disk.write('FHI1');
  disk.writeUInt32LE(bytes.length, 4);
  bytes.copy(disk, 8);
  return disk;
}

export function response(before, after) {
  if (after.length !== before.length || !after.subarray(0, output).equals(before.subarray(0, output)))
    throw new Error('Изменён вход HTTP');
  const page = after.subarray(output);
  if (!page.subarray(0, 4).equals(Buffer.from('FHO1')) || page.subarray(20).some(x => x))
    throw new Error('Некорректная страница результата HTTP');
  const code = page.readUInt32LE(4);
  if (code) throw new Error('Отказ FUMOS HTTP ' + code);
  const size = before.readUInt32LE(4), status = page.readUInt32LE(8);
  const offset = page.readUInt32LE(12), length = page.readUInt32LE(16);
  if (!status || status > offset || offset + length !== size)
    throw new Error('Недопустимый срез HTTP');
  const utf8 = new TextDecoder('utf-8', { fatal: true, ignoreBOM: true });
  return [utf8.decode(before.subarray(8, 8 + status)),
    length ? utf8.decode(before.subarray(8 + offset, 8 + size)).split('\n') : []];
}

function run(vz, image) {
  const bytes = Buffer.alloc(65537);
  let length = 0;
  while (length < bytes.length) {
    const n = readSync(0, bytes, length, bytes.length - length);
    if (!n) break;
    length += n;
  }
  const disk = request(bytes.subarray(0, length));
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
    if (process.argv.length !== 4) throw new Error('Укажите vz и образ FUMOS');
    process.stdout.write(JSON.stringify(run(...process.argv.slice(2))) + '\n');
  } catch (error) {
    console.error(error.message);
    process.exitCode = 1;
  }
}
