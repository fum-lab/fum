// Эталоны VirtIO. Исходный ответ и ожидаемые строки заданы независимо от графа.
import { readFileSync, writeFileSync } from 'node:fs';
import assert from 'node:assert/strict';

const page = 4096;
function example(number, bytes, code, result) {
  const disk = Buffer.alloc(18 * page);
  assert(bytes.length <= 65537);
  disk.write('FHI1');
  disk.writeUInt32LE(bytes.length, 4);
  bytes.copy(disk, 8);
  const name = 'http-' + number;
  writeFileSync(name + '.raw', disk, { flag: 'wx' });
  const reply = disk.subarray(17 * page);
  reply.write('FHO1');
  reply.writeUInt32LE(code, 4);
  if (!code) {
    const status = Buffer.from(result[0]);
    const body = Buffer.from(result[1].join('\n'));
    const offset = bytes.length - body.length;
    assert(bytes.subarray(0, status.length).equals(status));
    assert(bytes.subarray(offset).equals(body));
    reply.writeUInt32LE(status.length, 8);
    reply.writeUInt32LE(offset, 12);
    reply.writeUInt32LE(body.length, 16);
  }
  writeFileSync(name + '.expected', disk, { flag: 'wx' });
}

const rows = JSON.parse(readFileSync(0, 'utf8'));
assert.equal(rows.length, 43);
for (const [i, row] of rows.entries()) {
  assert.equal(typeof row.вход, 'string');
  if (row.отказ) assert.equal(row.отказ, 'диапазон-JSON');
  example(i, Buffer.from(row.вход), row.отказ ? 7 : 0, row.ожидание);
}
example('utf8', Buffer.concat([Buffer.from('HTTP/1.1 200 OK\r\n\r\n'), Buffer.from([0xf0, 0x9f])]), 1);
