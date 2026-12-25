// Эталоны VirtIO. Исходный ответ и ожидаемые строки заданы независимо от графа.
import { readFileSync, writeFileSync } from 'node:fs';
import assert from 'node:assert/strict';
import { request, response, outgoing, titleInput, htmlInput, titleRequest } from './канал-ответа.mjs';

const page = 4096;
function example(number, bytes, code, result, context, expected) {
  const disk = request(bytes, context);
  const original = Buffer.from(disk);
  const name = 'http-' + number;
  writeFileSync(name + '.raw', disk, { flag: 'wx' });
  const reply = disk.subarray(17 * page);
  reply.write(context ? 'FHO2' : 'FHO1');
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
    if (context) {
      const [statusCode, [action, record]] = expected;
      const words = [statusCode, action, record.length, ...record.slice(0, 4)];
      if (record.length) {
        const start = offset + result[1].slice(0, record[3]).reduce((n, s) => n + Buffer.byteLength(s) + 1, 0);
        words.push(start, Buffer.byteLength(record[4]));
      }
      words.forEach((value, i) => reply.writeUInt32LE(value, 20 + i * 4));
      assert.deepEqual(response(original, disk), [statusCode, result[1], expected[1]]);
    } else assert.deepEqual(response(original, disk), result);
  } else assert.throws(() => response(original, disk), { message: 'Отказ FUMOS HTTP ' + code });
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

const fixtures = name => JSON.parse(readFileSync(new URL(name + '.json', import.meta.url), 'utf8'));
const pages = fixtures('заголовок').map(row => [row.вход.join('\n'), [row.режим, row.ожидание]]);
pages.push(
  ['<TITLE data="> <title>fake" id=\'x>\'>real</TiTle>', [4, ['real']]],
  ['<bad x="<title>after</title>', [4, ['after']]],
  ['<titleX>fake</titleX><title\u00a0id=x>ok</title>', [4, ['ok']]],
  ['<meta>'.repeat(63) + '<!--' + '<title>fake</title>'.repeat(40) + '--><title>real</title>', [4, ['real']]],
  ['<meta>'.repeat(64) + '<title>late</title>', [4, ['late']]],
  ['<title>' + 'ё'.repeat(32000) + '</title>', [4, ['ё'.repeat(32000)]]]
);
for (const [i, [html, expected]] of pages.entries()) {
  const original = htmlInput(Buffer.from(html));
  const disk = Buffer.from(original), reply = disk.subarray(17 * page);
  reply.write('FHR1');
  reply.writeUInt32LE(expected[0], 4);
  if (expected[1].length) {
    reply.writeUInt32LE(Buffer.byteLength(expected[1][0]) + 1, 8);
    reply.write(expected[1][0], 12);
  }
  assert.deepEqual(response(original, disk), expected);
  writeFileSync('http-html-' + i + '.raw', original, { flag: 'wx' });
  writeFileSync('http-html-' + i + '.expected', disk, { flag: 'wx' });
}
function exchange(i, bytes, error, status, expected) {
  const original = titleRequest(bytes);
  const disk = Buffer.from(original), reply = disk.subarray(17 * page);
  reply.write('FHO3');
  reply.writeUInt32LE(error, 4);
  reply.writeUInt32LE(status, 8);
  if (expected) {
    reply.write('FHR1', 12);
    reply.writeUInt32LE(expected[0], 16);
    if (expected[1].length) {
      reply.writeUInt32LE(Buffer.byteLength(expected[1][0]) + 1, 20);
      reply.write(expected[1][0], 24);
    }
  }
  if (error) assert.throws(() => response(original, disk), { message: 'Отказ FUMOS HTTP ' + error });
  else assert.deepEqual(response(original, disk), [status, expected ? expected[1] : []]);
  writeFileSync('http-combined-' + i + '.raw', original, { flag: 'wx' });
  writeFileSync('http-combined-' + i + '.expected', disk, { flag: 'wx' });
}
const ok = 'HTTP/1.1 200 OK\r\n';
for (const [i, [html, expected]] of pages.entries()) {
  const header = ok + 'X-Test: <title>ignore</title>\r\nContent-Length: ' + Buffer.byteLength(html) + '\r\n\r\n';
  exchange(i, Buffer.from(header + html), 0, 200, expected);
}
exchange('missing', Buffer.from('HTTP/1.1 404 Missing\r\n\r\n<title>ignore</title>'), 0, 404);
exchange('length', Buffer.from(ok + 'Content-Length: 1\r\n\r\n<title>ignore</title>'), 7, 0);
exchange('utf8', Buffer.concat([Buffer.from(ok + '\r\n'), Buffer.from([0xff])]), 1, 0);
exchange('empty', Buffer.from(ok + '\r\n'), 0, 200, [0, []]);
exchange('lines', Buffer.from(ok + '\r\n<title>a\r\nb</title>'), 0, 200, [4, ['a\r\nb']]);
const titles = JSON.parse(readFileSync('title.json', 'utf8'));
const documents = JSON.parse(readFileSync('blocks.json', 'utf8'));
assert.equal(titles.length, 20);
assert.equal(documents.length, 14);
const longTitles = [4084, 4085, 65535].map(n => {
  const expected = 'a'.repeat(n - 4) + '🙂';
  return {вход: [0, [['title', expected], ['/title', '']]], ожидание: [4, [expected]]};
});
for (const [i, row] of [...titles, ...documents, ...longTitles].entries()) {
  const blocks = row.блоки ? row.вход[2] : [row.вход[1]];
  if (row.отказ) {
    assert.throws(() => titleInput(blocks));
    continue;
  }
  const original = titleInput(blocks);
  const disk = Buffer.from(original);
  const reply = disk.subarray(17 * page);
  const [mode, values] = row.ожидание;
  reply.write('FHR1');
  reply.writeUInt32LE(mode, 4);
  if (values.length) {
    reply.writeUInt32LE(Buffer.byteLength(values[0]) + 1, 8);
    assert.equal(reply.write(values[0], 12), Buffer.byteLength(values[0]));
  }
  assert.deepEqual(response(original, disk), row.ожидание);
  writeFileSync('http-title-' + i + '.raw', original, { flag: 'wx' });
  writeFileSync('http-title-' + i + '.expected', disk, { flag: 'wx' });
}
assert.throws(() => titleInput([[['x', 'a'.repeat(65536)]]]));
const requests = fixtures('запрос');
assert.equal(requests.length, 3);
for (const [i, row] of requests.entries()) {
  const original = outgoing(...row.вход);
  const disk = Buffer.from(original);
  const reply = disk.subarray(17 * page);
  reply.write('FHS1');
  reply.writeUInt32LE(Buffer.byteLength(row.ожидание), 4);
  reply.write(row.ожидание, 8);
  assert.equal(response(original, disk), row.ожидание);
  writeFileSync('http-request-' + i + '.raw', original, { flag: 'wx' });
  writeFileSync('http-request-' + i + '.expected', disk, { flag: 'wx' });
}
const answers = fixtures('ответ');
assert.equal(answers.length, 8);
for (const [i, row] of answers.entries()) {
  const [wanted, received, code, attention, index, lines] = row.вход;
  const status = 'HTTP/1.1 ' + code + ' Test';
  example('answer-' + i, Buffer.from(status + '\r\n\r\n' + lines.join('\n')), 0,
    [status, lines], [...wanted, ...received, attention, index], [code, row.ожидание]);
}
const statuses = fixtures('статус');
assert.equal(statuses.length, 10);
for (const [i, row] of statuses.entries()) {
  const status = row.вход, code = row.ожидание;
  const error = row.отказ ? {'значение': 1, 'путь-JSON': 12, 'диапазон-JSON': 7}[row.отказ] : 0;
  assert.notEqual(error, undefined);
  example('status-' + i, Buffer.from(status + '\r\n\r\n'), error,
    [status, []], [1,1,1,1,1,0], [code, [({200:1,302:2,404:3})[code], []]]);
}
