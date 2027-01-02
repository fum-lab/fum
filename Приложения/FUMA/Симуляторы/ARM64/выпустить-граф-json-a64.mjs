import { execFileSync } from "node:child_process";
import { resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { tables as unicodeTables } from '../../../../fuma/packages/правила-unicode/исполнить-правила.mjs';
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { gcb, incb } from '../../../../fuma/packages/правила-unicode/классы-графем.mjs';
import { lazyPair } from '../../../../fuma/packages/правила-unicode/графы-нормализации.mjs';
import { normalizationStream } from '../../../../fuma/packages/правила-unicode/поток-нормализации.mjs';

// Вне точного диапазона Number берём цифры из JSON до округления.
const parse = text => JSON.parse(text, (_, value, context) => {
  if (typeof value !== 'number' || Number.isSafeInteger(value)) return value;
  if (!context?.source || !/^-?\d+$/.test(context.source))
    throw new Error('Ожидалось точное целое JSON');
  if (context.source.replace(/^-/, '').length > 19) throw new Error('Целое вне диапазона Int64');
  const integer = BigInt(context.source);
  if (BigInt.asIntN(64, integer) !== integer) throw new Error('Целое вне диапазона Int64');
  return integer;
});
const read = path => parse(readFileSync(path, 'utf8'));
const streaming = process.argv[3] === '--поток-ucd';
const graphemeProperty = process.argv[3] === '--свойства-ucd-гостя';
const ldml = process.argv[3] === '--поток-ldml';
const page = process.argv[3] === '--рецепт-страницы';
const editorDisk = process.argv[3] === '--диск-leap';
const editor = editorDisk || process.argv[4] === '--профиль-редактора';
const unixStream = process.argv[3] === '--поток-unix';
const unixJournal = process.argv[3] === "--журнал-unix";
const httpInput = process.argv[3] === '--ответ-http';
const translatorDisk = process.argv[3] === '--диск-транслятора';
// Привязка к выходным страницам VirtIO. Отпечатки вычисляем по тем же байтам, которые переводим.
const sitePages = process.argv[4] === '--порции-мест';
const siteSources = sitePages || process.argv[4] === '--источники-мест';
const raster = ['--растр-utf8', '--растр-окна'].includes(process.argv[4]);
const valueRecord = fields => siteSources ? 'graph_value(' + fields + ')' : '(Value){' + fields + '}';
const siteBytes = siteSources || process.argv[4] === '--поток-мест' ? readFileSync(process.argv[3]) : null;
const siteTable = [];
const siteDigest = bytes => 'sha256:' + createHash('sha256').update(bytes).digest('hex');
const cases = translatorDisk || httpInput || unixJournal || unixStream || streaming || graphemeProperty || ldml || page || editorDisk ? null :
  siteBytes ? parse(siteBytes.toString('utf8')) : read(process.argv[3]);
const kernelLimits = process.argv[4] === '--пределы-самопоставки';
if (kernelLimits && !Array.isArray(cases)) throw new Error('Для пределов самопоставки нужен массив проверок');
const stringProfile = editor ? 'editor' :
  (ldml || ['--профиль-подписи-ldml','--растр-окна'].includes(process.argv[4]) ? 'ldml' : 'ascii');
const binary = new Map([
  ['побитовое-или', '|'], ['побитовое-исключающее-или', '^'],
  ['равно', '='], ['меньше', '<'], ['побитовое-и', '&'], ['сложить', '+'], ['умножить', '*'], ['вычесть', '-'],
]);
const names = new Map();
let rootKey;
const interfaces = JSON.parse(readFileSync(new URL("../../../../fuma/типы-интерфейса.json", import.meta.url), "utf8"));
const kinds = new Map(interfaces.map(t => [t.имя, t.arm64]));
const mismatch = (value, kind) => kind === 'JSON' ? value + '.kind > OBJECT' : value + '.kind != ' + kind;
const fixtureErrors = new Map([
  ['предел-структуры', 'GRAPH_STRUCTURE_ERROR'],
  ['повтор-поля', 'GRAPH_DUPLICATE_KEY'],
  ['предел-определения', 'GRAPH_INPUT_LIMIT'],
  ['цикл-зависимостей', 'GRAPH_DEPENDENCY_CYCLE'],
  ['нехватка-ячеек', 'GRAPH_CELL_SHORTAGE'],
  ['индекс', 'GRAPH_SCALAR_INDEX_ERROR'],
  ['тип-целого', 'GRAPH_INTEGER_TYPE_ERROR'],
  ['тип-строки', 'GRAPH_STRING_TYPE_ERROR'],
  ['тип-JSON', 'GRAPH_TYPE_ERROR'],
  ['путь-JSON', 'GRAPH_PATH_ERROR'],
  ['значение', 'GRAPH_VALUE_ERROR'],
  ['раскладка-строк', 'GRAPH_LINE_ERROR'],
  ['тип-входа', 'GRAPH_INPUT_TYPE_ERROR'],
  ['тип-выхода', 'GRAPH_OUTPUT_TYPE_ERROR'],
  ['профиль-ascii', 'GRAPH_ASCII_PROFILE_ERROR'],
  ['диапазон-графем', 'GRAPH_RANGE_ERROR'],
  ['деление', 'GRAPH_DIVISION_ERROR'],
  ['деление-JSON', 'GRAPH_DIVISION_ERROR'],
  ['схема', 'GRAPH_SCHEMA_ERROR'],
  ['диапазон-JSON', 'GRAPH_REQUIRED_RANGE_ERROR'],
  ['профиль-текста-ldml', 'GRAPH_LDML_TEXT_ERROR'],
  ['профиль-текста-редактора', 'GRAPH_EDITOR_TEXT_ERROR'],
]);
let number = 0;
const fresh = () => 'v' + number++;
const require = (condition, message) => {
  if (!condition) throw new Error(message);
};

function symbol(value) {
  require(typeof value === 'string', 'Имя должно быть строкой');
  return byteLiteral(Buffer.from(value, 'utf8'));
}

function byteLiteral(bytes) {
  const literal = Array.from(bytes, byte => '\\' + byte.toString(8).padStart(3, '0')).join('');
  return 'text("' + literal + '", ' + bytes.length + ')';
}

// Как в ГрафJSON.раскрытьОбласти, право существует только при проверке графа.
function lowerRegions(graph) {
  const live = new Map(), rights = new Set(), ranges = [];
  const check = valid => require(valid, 'право-записи');
  const integer = x => typeof x === 'bigint' || Number.isSafeInteger(x);
  const limit = (1n << 63n) - 1n;
  const variable = x => Array.isArray(x) && x.length === 2 && x[0] === 'переменная' && typeof x[1] === 'string';
  function readable(x) {
    if (!rights.size || !x || typeof x !== 'object') return;
    check(!variable(x) || !rights.has(x[1]));
    Object.values(x).forEach(readable);
  }
  function take(ref) {
    check(variable(ref) && live.has(ref[1]));
    const region = live.get(ref[1]);
    live.delete(ref[1]);
    return region;
  }
  function lower(x, name) {
    const op = Array.isArray(x) && x[0];
    if (op === 'опубликовать-область') {
      const {start, next, end, base} = take(x[1]);
      check(x.length === 2 && next === end);
      return base ? ['массив', ['сложить', base, start], x[1]] : x[1];
    }
    if (name !== undefined && op === 'область-записи') {
      const [,start,size,base] = x;
      check((x.length === 3 || x.length === 4 && variable(base)) &&
        integer(start) && integer(size) && start >= 0 && size > 0);
      readable(base);
      const end = BigInt(start) + BigInt(size);
      check(end <= limit && ranges.every(r => r.base?.[1] === base?.[1] &&
        (end <= r.start || start >= r.end)));
      const region = {start, next:BigInt(start), end, base};
      ranges.push(region);
      live.set(name,region);
      rights.add(name);
      return base ? ['без-элемента',['массив',['потребовать-диапазон',base,0,limit-end]],0] : ['массив'];
    }
    if (name !== undefined && op === 'дописать-байты') {
      const [,ref,offset,...bytes] = x;
      const region = take(ref);
      check(integer(offset) && BigInt(offset) === region.next && bytes.length >= 1 &&
        bytes.length <= 64 && region.next + BigInt(bytes.length) <= region.end);
      const values = bytes.map(byte => {
        readable(byte);
        check(!integer(byte) || byte >= 0 && byte <= 255);
        return ['потребовать-диапазон',byte,0,255];
      });
      live.set(name,{...region,next:region.next+BigInt(bytes.length)});
      rights.add(name);
      return ['соединить-массивы',ref,['массив',...values]];
    }
    readable(x);
    return x;
  }
  const bindings = graph.переменные.map(b => ({...b,значение:lower(b.значение,b.имя)}));
  const result = lower(graph.результат);
  check(!live.size && (!rights.size || bindings.length <= 64));
  return {...graph,переменные:bindings,результат:result};
}

let emittedValidator = false;
function emitValidator() {
  if (emittedValidator) return;
  const model = readFileSync(new URL('../../../../Прототипы/память-структурирующих-операторов/Sources/FUMStructuringOperatorMemory/ГрафJSON.swift',import.meta.url),'utf8');
  const table = model.match(/static let арности: .*? = \[([^\]]+)\]/)?.[1];
  require(table, 'Нет таблицы арностей ГрафJSON');
  const rules = table.split(',').map(s=>s.trim()).filter(Boolean).map(s=>{
    const row = s.match(/^"([^"]+)":\s*(\d+)\.\.\.(\d+)$/);
    require(row, 'Неверная запись таблицы арностей');
    return 'if (same_text(op,'+symbol(row[1])+')) return n >= '+row[2]+' && n <= '+row[3]+';';
  });
  require(rules.length, 'Пустая таблица арностей');
  source.push('static int graph_arity(Value op, int n) {\n'+rules.join('\n')+'\nreturn 0;\n}');
  const excluded = [];
  for (let cp=0;cp<=0x10ffff;cp++) {
    if (!/[\p{Cc}\p{Cf}]/u.test(String.fromCodePoint(cp))) continue;
    if (excluded.at(-1)?.[1] === cp-1) excluded.at(-1)[1]=cp;
    else excluded.push([cp,cp]);
  }
  source.push('static int excluded_name_scalar(int cp) { return '+
    excluded.map(([a,b])=>'(cp >= '+a+' && cp <= '+b+')').join(' || ')+'; }');
  source.push('#include "допустимость-графа.h"');
  emittedValidator = true;
}

class Emitter {
  calls = new Set();
  lines = [];
  depth = 1;

  line(text) { this.lines.push('    '.repeat(this.depth) + text); }

  value(code) {
    const name = fresh();
    this.line('Value ' + name + ' = ' + code + ';');
    return name;
  }

  block(header, body) {
    this.line(header + ' {');
    ++this.depth;
    body();
    --this.depth;
    this.line('}');
  }

  collection(kind, items, count) {
    const value = this.value('reserve(' + kind + ', ' + count + ')');
    if (siteSources && kind === 'ARRAY') this.line(value + '.origin = FUMA_PARTS;');
    if (items.length) {
      this.block('if (' + value + '.kind != INVALID)', () =>
        items.forEach((item, index) => this.line('cells[' + value + '.data + ' + index + '] = ' + item + ';')));
    }
    return value;
  }

  atom(node) {
    if (node === null) return this.value(valueRecord('0, 0, NIL'));
    if (typeof node === 'boolean') return this.value(valueRecord(Number(node) + ', 0, BOOL'));
    if (typeof node === 'string') return this.value(symbol(node));
    if (typeof node === 'bigint' && node === -(1n << 63n)) return this.value(valueRecord('INT64_MIN, 0, INT'));
    require(typeof node === 'bigint' || Number.isSafeInteger(node), 'Ожидалось целое в точном диапазоне генератора');
    return this.value(valueRecord('INT64_C(' + node + '), 0, INT'));
  }

  object(node, child) {
    // Сначала выпускаем вычисления, затем размещаем ячейки в порядке ключей UTF-8.
    const fields = Object.entries(node).map(([key, item]) =>
      [Buffer.from(key), this.value(symbol(key)), child(item, key)]);
    fields.sort(([a], [b]) => Buffer.compare(a, b));
    const values = fields.flatMap(([, key, value]) => [key, value]);
    return this.collection('OBJECT', values, fields.length);
  }

  data(node) {
    if (Array.isArray(node)) return this.collection('ARRAY', node.map(item => this.data(item)), node.length);
    if (node !== null && typeof node === 'object') return this.object(node, item => this.data(item));
    return this.atom(node);
  }

  expression(node, scope) {
    const emit = item => this.expression(item, scope);
    if (!Array.isArray(node)) {
      require(node !== null && typeof node !== 'boolean', 'В выражении нужен явный оператор литерала');
      if (typeof node === 'object') return this.object(node, emit);
      return this.atom(node);
    }
    const [operation, ...args] = node;
    const arity = (min, max = min) => require(args.length >= min && args.length <= max, 'Арность ' + operation);
    if (binary.has(operation)) {
      arity(2);
      const [left, right] = args.map(emit);
      return this.value('binary(' + left + ', ' + right + ", '" + binary.get(operation) + "')");
    }
    switch (operation) {
    case 'переменная':
      arity(1);
      require(scope.has(args[0]), 'Неизвестная переменная: ' + args[0]);
      return scope.get(args[0]);
    case 'истина': case 'ложь': case 'null':
      arity(0);
      return this.atom(operation === 'null' ? null : operation === 'истина');
    case 'если': {
      arity(3);
      const condition = emit(args[0]);
      const result = fresh();
      this.line('Value ' + result + ';');
      this.block('if (truth(' + condition + '))', () => this.line(result + ' = ' + emit(args[1]) + ';'));
      this.block('else', () => this.line(result + ' = ' + emit(args[2]) + ';'));
      return result;
    }
    case 'путь': {
      arity(2, 10);
      const [root, ...keys] = args.map(emit);
      return keys.reduce((value, key) => this.value('path(' + value + ', ' + key + ', 0)'), root);
    }
    case 'индекс-равных':
      arity(1);
      return this.value('first_equal_indices(' + emit(args[0]) + ')');
    case 'без-элемента':
      arity(2);
      return this.value('without_item(' + args.map(emit).join(', ') + ')');
    case 'путь-при-совпадении':
    case 'путь-или-null': {
      arity(2, 10);
      const [value, ...keys] = args.map(emit);
      const match = operation === 'путь-при-совпадении' ? 1 : 0;
      return this.value('optional_path(' + value + ', (Value[]){' + keys.join(', ') + '}, ' + keys.length + ', ' + match + ')');
    }
    case 'потребовать-диапазон': {
      arity(3);
      const [value, lower, upper] = args.map(emit);
      return this.value(value + '.kind == INT && ' + lower + '.kind == INT && ' + upper + '.kind == INT'
        + ' && ' + lower + '.data <= ' + value + '.data && ' + value + '.data <= ' + upper + '.data'
        + ' ? ' + value + ' : graph_error(GRAPH_REQUIRED_RANGE_ERROR)');
    }
    case 'допустимый-граф-JSON':
      arity(1);
      emitValidator();
      return this.value(valueRecord('valid_graph(' + emit(args[0]) + '), 0, BOOL'));
    case 'байтов-JSON':
      arity(1);
      return this.value('graph_json_bytes(' + emit(args[0]) + ')');
    case 'код-вида': {
      this.line('_Static_assert(NIL == 0 && BOOL == 1 && INT == 2 && TEXT == 3 && ARRAY == 4 && OBJECT == 5, "FUMA JSON kind codes");');
      arity(1);
      const kind = emit(args[0]) + '.kind';
      return this.value('(' + kind + ' == INVALID ? graph_error(GRAPH_TYPE_ERROR) : '
        + valueRecord(kind + ' == LOOKUP ? OBJECT : ' + kind + ', 0, INT') + ')');
    }
    case 'это-целое':
      arity(1);
      return this.value(valueRecord(emit(args[0]) + '.kind == INT, 0, BOOL'));
    case 'не-null':
      arity(1);
      return this.value(valueRecord(emit(args[0]) + '.kind != NIL, 0, BOOL'));
    case 'длина': {
      arity(1);
      return this.value('graph_length(' + emit(args[0]) + ')');
    }
    case 'массив':
      arity(0, 64);
      return this.collection('ARRAY', args.map(emit), args.length);
    case 'свернуть-массив':
    case 'упорядочить-множество-целых':
    case 'обойти-множество-целых': {
      const fold = operation === 'свернуть-массив';
      const outer = fold && raster ? fresh() : null;
      if (outer) this.line('const uint32_t ' + outer + ' = cursor;');
      require(this.composition, fold ? 'Свёртка требует граф v2' : 'множество-тип');
      const sorted = operation === 'упорядочить-множество-целых';
      arity(fold ? 5 : sorted ? 2 : 6);
      const [set, order, initial, itemName, stateName, step] = fold ? [args[0], null, ...args.slice(1)] : args;
      require(sorted || (typeof itemName === 'string' && typeof stateName === 'string' && itemName !== stateName),
        'Нужны разные имена элемента и состояния');
      let items;
      if (fold) {
        require(itemName && stateName && !scope.has(itemName) && !scope.has(stateName), 'Нужны свободные имена свёртки');
        items = emit(set);
      } else {
        require(Array.isArray(set) && set[0] === 'множество-целых', 'Нужен конструктор множества');
        require(set.length <= 65, 'Не более 64 аргументов множества');
        require(order === 'модуль-целого-затем-целое@1', 'Неизвестный порядок множества');
        items = this.collection('ARRAY', set.slice(1).map(emit), set.length - 1);
        this.line('order_integer_set(&' + items + ');');
      }
      if (sorted) return items;
      const floor = fold && raster ? fresh() : null;
      if (floor) this.line('FoldArena ' + floor + ' = {cursor, cursor};');
      const state = this.value(emit(initial));
      if (fold) this.line('if (' + items + '.kind != ARRAY) ' + state + ' = invalid();');
      else this.line('if (' + state + '.kind != INT) ' + state + ' = invalid();');
      const i = fresh();
      this.block('for (uint32_t ' + i + ' = 0; !failed && ' + i + ' < ' + items + '.count; ++' + i + ')', () => {
        const item = this.value(siteSources ? 'graph_part(' + items + ', ' + i + ')' : 'cells[' + items + '.data + ' + i + ']');
        this.line('(void)' + item + ';');
        const mark = floor ? fresh() : null;
        if (mark) this.line('const uint32_t ' + mark + ' = cursor;');
        if (floor) this.line('FUMA_COPY_ENTER(' + state + ', ' + i + ');');
        const result = this.expression(step, new Map([...scope, [itemName, item], [stateName, state]]));
        if (floor) this.line('FUMA_COPY_LEAVE();');
        if (result !== state) this.line(state + ' = ' + result + ';');
        if (floor) this.line('retain_fold_step(&' + floor + ', ' + mark + ', &' + state + ');');
        if (!fold) this.line('if (' + state + '.kind != INT) ' + state + ' = invalid();');
      });
      if (outer) this.line('retain_flat_result(' + outer + ', &' + state + ');');
      return state;
    }
    case 'свернуть-массивы-дерева':
    case 'преобразовать-дерево': {
      const fold = operation === 'свернуть-массивы-дерева';
      arity(fold ? 5 : 3);
      const names = fold ? args.slice(2, 4) : [args[1]];
      require(names.every(n => typeof n === 'string' && n && !scope.has(n)) && new Set(names).size === names.length, 'Нужны свободные имена обхода');
      const input = emit(args[0]);
      const state = fold ? this.value(emit(args[1])) : null;
      const transition = fresh();
      const root = new URL("../../../../", import.meta.url);
      const plan = parse(execFileSync(fileURLToPath(new URL(".build/debug/fum-konstruktor", root)),
        ["развернуть-исходник", "fuma/packages/обход-дерева/переход-обхода-дерева.fuma", "--без-вм"], { cwd: root, encoding: "utf8" }));
      source.push('static Value ' + transition + '(Value input) {\n' +
        new Emitter().graph(plan.шаги[0].аргументы.граф) + '\n}');
      const result = this.value(input);
      // Локальные координаты ячеек ARM64. Порядок и смещение задаёт граф перехода.
      this.block('', () => {
        this.line('int64_t parent = -1; uint32_t done = 0;');
        this.block('while (!failed)', () => {
          this.line('Value node = ' + result + ';');
          this.line('uint32_t width = node.kind == ARRAY ? 1 : node.kind == OBJECT ? 2 : 0;');
          this.line('if (node.kind == LOOKUP || node.kind == INVALID) { invalid(); break; }');
          if (fold) {
            this.block('if (node.kind == ARRAY && !done)', () => {
              const item = this.value('node');
              this.line('(void)' + item + ';');
              const step = this.expression(args[4], new Map([...scope, [names[0], item], [names[1], state]]));
              this.line(state + ' = ' + step + ';');
            });
          } else {
            this.line('if (width && !done) {');
            this.line('  Value copy = reserve(node.kind, node.count); if (failed) break;');
            this.line('  for (uint32_t i = 0; i < width * node.count; ++i) cells[copy.data+i] = cells[node.data+i];');
            this.line('  node = copy;');
            this.line('}');
          }
          this.line('uint32_t mark = cursor; Value frame = reserve(ARRAY, 3); if (failed) break;');
          this.line('cells[mark] = ' + valueRecord('width,0,INT') + '; cells[mark+1] = ' +
            valueRecord('width ? node.count : 0,0,INT') + '; cells[mark+2] = ' + valueRecord('done,0,INT') + ';');
          this.line('Value offset = ' + transition + '(frame); cursor = mark;');
          this.line('if (failed || offset.kind != INT || offset.data < -1 || offset.data >= (int64_t)width * node.count) { invalid(); break; }');
          this.line('if (offset.data >= 0) {');
          this.line('  (void)reserve(ARRAY, 3); if (failed) break;');
          this.line('  cells[mark] = node; cells[mark+1] = ' + valueRecord('parent,done,INT') + '; cells[mark+2] = offset;');
          this.line('  parent = mark; done = 0; ' + result + ' = cells[node.data + offset.data]; continue;');
          this.line('}');
          if (!fold) {
            const local = this.value('node');
            this.line('(void)' + local + ';');
            const body = this.expression(args[2], new Map([...scope, [args[1], local]]));
            this.line(result + ' = ' + body + ';');
          }
          this.line('if (failed || parent < 0) break;');
          this.line('node = cells[parent];');
          if (!fold) this.line('cells[node.data + cells[parent+2].data] = ' + result + ';');
          this.line(result + ' = node; done = cells[parent+1].count + 1; parent = cells[parent+1].data;');
        });
      });
      return state ?? result;
    }
    case 'отобразить': {
      arity(3);
      const floor = raster ? fresh() : null;
      if (floor) this.line('const uint32_t ' + floor + ' = cursor;');
      const source = emit(args[0]);
      require(typeof args[1] === 'string', 'Связка отображения должна быть именем');
      const output = this.value(source + '.kind == ARRAY ? reserve(ARRAY, ' + source + '.count) : invalid()');
      if (siteSources) this.line(output + '.origin = FUMA_PARTS;');
      const index = fresh();
      this.block('for (uint32_t ' + index + ' = 0; ' + index + ' < ' + output + '.count; ++' + index + ')', () => {
        const element = this.value(siteSources ? 'graph_part(' + source + ', ' + index + ')' : 'cells[' + source + '.data + ' + index + ']');
        this.line('(void)' + element + ';');
        const result = this.expression(args[2], new Map([...scope, [args[1], element]]));
        this.line('cells[' + output + '.data + ' + index + '] = ' + result + ';');
      });
      if (floor) this.line('retain_flat_result(' + floor + ', &' + output + ');');
      return output;
    }
    case 'разложить-бустрофедон': {
      arity(4);
      if (!emittedLineTurn) {
        const turn = read(new URL('../../../../fuma/packages/текстовый-буфер/поворот-строки.json', import.meta.url));
        require(turn.версия === 6, 'Нужна версия 6 графа поворота');
        emittedLineTurn = true; source.push('static Value line_turn(Value input) {\n'
          + new Emitter().graph(turn.шаги[0].аргументы.граф) + '\n}');
      }
      return this.value('layout_rows(' + args.map(emit).join(', ') + ', line_turn)');
    }
    case 'разложить-строки': {
      arity(2, 3);
      const values = args.map(emit);
      if (values.length === 2) values.push(valueRecord('0, 0, NIL'));
      return this.value('layout_lines(' + values.join(', ') + ')');
    }
    case 'сумма': {
      arity(1);
      // Число или null не ссылается на временные ячейки аргумента.
      const mark = fresh();
      this.line('uint32_t ' + mark + ' = cursor;');
      const result = this.value('scan_sum(' + emit(args[0]) + ', 0)');
      this.line('cursor = ' + mark + ';');
      return result;
    }
    case 'префиксные-суммы':
      arity(1);
      return this.value('scan_sum(' + emit(args[0]) + ', 1)');
    case 'разделить-точно':
      arity(2);
      return this.value('divide_exact(' + args.map(emit).join(', ') + ')');
    case 'разделить-неотрицательные-вниз':
      arity(2);
      return this.value('divide_nonnegative(' + args.map(emit).join(', ') + ')');
    case 'разбить-диапазон-после-замены':
      arity(5);
      return this.value('split_after_replace(' + args.map(emit).join(', ') + ')');
    case 'разбить-перед-и-после':
      arity(3);
      return this.value('split_markers(' + args.map(emit).join(', ') + ')');
    case 'прочитать-скаляр-с-префиксом':
      arity(5);
      return this.value('read_prefixed_scalar(' + args.map(emit).join(', ') + ')');
    case 'замыкание-зависимостей':
      arity(2);
      return this.value('dependency_closure(' + args.map(emit).join(', ') + ')');
    case 'скаляр-строки':
      arity(2);
      return this.value('text_scalar_at(' + args.map(emit).join(', ') + ')');
    case 'скаляры-строки':
      arity(1);
      return this.value('text_scalars(' + emit(args[0]) + ')');
    case 'в-строку':
      arity(1);
      return this.value('decimal_text(' + emit(args[0]) + ')');
    case 'найти-графемы':
      arity(4);
      return this.value('find_' + stringProfile + '_graphemes(' + args.map(emit).join(', ') + ')');
    case 'число-графем':
      arity(1);
      return this.value(stringProfile + '_grapheme_count(' + emit(args[0]) + ')');
    case 'заменить-графемы': case 'заменить-графемы-с-правкой': {
      arity(4, operation === 'заменить-графемы' ? 4 : 5);
      if (process.argv[4] === '--растр-окна' && operation === 'заменить-графемы-с-правкой') {
        const [value,start,end,insert,selection=end] = args.map(emit);
        return this.value('ldml_replace(' + [value,start,end,insert,selection,1].join(', ') + ')');
      }
      if (!editor) {
        require(operation === 'заменить-графемы', 'Нужен профиль редактора');
        return this.value('replace_' + stringProfile + '_graphemes(' + args.map(emit).join(', ') + ')');
      }
      const [value, start, end, insert, selection = end] = args.map(emit);
      return this.value('replace_editor_graphemes(' + [
        value, start, end, insert, selection, Number(args.length === 5), Number(operation === 'заменить-графемы-с-правкой'),
      ].join(', ') + ')');
    }
    case 'соединить': {
      arity(1, 64);
      const parts = args.map(emit);
      for (const part of parts) this.line('if (' + part + '.kind != TEXT) graph_error(GRAPH_STRING_TYPE_ERROR);');
      const items = this.collection('ARRAY', parts, args.length);
      return this.value('join_text(text("", 0), ' + items + ')');
    }
    case 'соединить-строки': {
      arity(2);
      const floor = raster ? fresh() : null;
      if (floor) this.line('const uint32_t ' + floor + ' = cursor;');
      const [separator, items] = args.map(emit);
      if (floor) return this.value('raster_join_text(' + floor + ', ' + separator + ', ' + items + ')');
      return this.value('join_text(' + separator + ', ' + items + ')');
    }
    case 'соединить-массивы':
      arity(0, 64);
      if (!args.length) return this.collection('ARRAY', [], 0);
      return this.value('concat((Value[]){' + args.map(emit).join(', ') + '}, ' + args.length + ')');
    case 'вызвать': {
      require(this.composition, 'граф');
      arity(4);
      require(typeof args[0] === 'string' && args[0].length > 0, 'Нет имени места вызова');
      const key = JSON.stringify([args[1], args[2]]);
      require(key !== rootKey, 'цикл-определений');
      const functionName = names.get(key);
      if (!functionName) {
        const known = [...names.keys()].some(k => JSON.parse(k)[0] === args[1]);
        throw new Error((known ? 'версия-определения' : 'нет-определения') + ': ' + args.slice(0, 3).join('/'));
      }
      this.calls.add(functionName);
      const actual = emit(args[3]);
      const call = siteSources ? fresh() : null;
      if (siteBytes) {
        // Та же тройка строк, что у ПотокВызовов.отпечатокМеста. Само имя на диск не попадает.
        const key = siteDigest(JSON.stringify([args[0], args[1], String(args[2])]));
        require(!siteTable.includes(key), 'Неоднозначное место. Выпустите граф с --адреса-мест');
        this.line('FUMA_SITE("[' + siteTable.length + ']\\n");');
        if (siteSources) this.line('uint32_t ' + call + ' = site_argument(' + actual + ');');
        if (sitePages) this.line('site_event_written();');
        siteTable.push(key);
      }
      const result = this.value(functionName + '(' + actual + ')');
      if (siteSources) this.line(result + '.origin = ' + call + ';');
      if (siteBytes) this.line('FUMA_SITE("[]\\n");');
      if (sitePages) this.line('site_event_written();');
      return result;
    }
    default:
      throw new Error('ARM64 не поддерживает узел ' + operation);
    }
  }

  graph(graph, inputKind = null, schema = 'fuma.граф-JSON.2', outputKind = null) {
    this.composition = schema === 'fuma.граф-JSON.2';
    require(graph?.схема === schema && graph.числа === 'целые64-без-дробей'
      && Array.isArray(graph.переменные) && Object.hasOwn(graph, 'результат'), 'Неподдерживаемая форма графа');
    if (this.composition) graph = lowerRegions(graph);
    if (inputKind)
      this.line('if (' + mismatch('input', inputKind) + ') return graph_error(GRAPH_INPUT_TYPE_ERROR);');
    else this.line('(void)input;');
    const scope = new Map([['вход', 'input']]);
    for (const binding of graph.переменные) {
      require(typeof binding.имя === 'string' && !scope.has(binding.имя), 'Повтор или отсутствие имени');
      const value = this.expression(binding.значение, scope);
      this.line('(void)' + value + ';');
      scope.set(binding.имя, value);
    }
    const result = this.expression(graph.результат, scope);
    this.line('if (failed) return graph_error(failed);');
    if (outputKind)
      this.line('if (' + mismatch(result, outputKind) + ') return graph_error(GRAPH_OUTPUT_TYPE_ERROR);');
    this.line('return ' + result + ';');
    return this.lines.join('\n');
  }
}

const source = [];
if (translatorDisk || cases?.some?.(row => row?.входJSON !== undefined)) {
  const {decomposition, ranges} = unicodeTables();
  const canonical = new Map(decomposition.filter(([,tag]) => tag === null).map(([c,,v]) => [c,v]));
  const expand = c => canonical.has(c) ? canonical.get(c).flatMap(expand) : [c];
  const classes = new Map();
  for (const [lo,hi,ccc] of ranges.CCC)
    for (let c=lo;c<=hi;c++) if (ccc) classes.set(c,ccc);
  const rows = [...new Set([...canonical.keys(), ...classes.keys()])].sort((a,b)=>a-b).map(c => {
    const points = expand(c);
    if (points.length > 4 || points.length > 2*Buffer.byteLength(String.fromCodePoint(c)))
      throw Error('Превышено раскрытие ключа JSON');
    return '{'+c+',{'+points.map(v => v + (classes.get(v) ?? 0)*0x1000000).join(',')+'}}';
  });
  source.push('static const struct { unsigned code, parts[4]; } json_nfd[] = {\n'+rows.join(',\n')+'\n};');
}
let emittedLineTurn = false;
if (graphemeProperty) source.push('#define FUMA_GRAPH_CELL_LIMIT 262144');
if (siteSources) source.push('#define FUMA_SITE_SOURCES');
if (sitePages) source.push('#define FUMA_SITE_PAGES');
if (raster) source.push('#define FUMA_RASTER_ARENA');
source.push('#include "граф-json-a64.h"');
if (siteBytes) {
  require(Array.isArray(cases) && cases.length === 1 && cases[0] && Object.keys(cases[0]).length === 2 &&
    Object.hasOwn(cases[0], 'вход') && Object.hasOwn(cases[0], 'ожидание'),
    'Для потока мест нужен один вход с ожидаемым ответом');
  source.push('#include "поток-мест.h"');
}
if (Array.isArray(cases) && cases.some(row => row?.байтыСеанса))
  source.push('#include "сеанс-jsonl.h"');
// Проверяем тот же разобранный граф, который будет выпущен. При неполном
// выводе остаются все динамические проверки, включая вход и выход вызова.
const constructorPath = process.env.FUMA_CONSTRUCTOR?.includes('/')
  ? resolve(process.env.FUMA_CONSTRUCTOR)
  : process.env.FUMA_CONSTRUCTOR || fileURLToPath(new URL('../../../../.build/release/fum-konstruktor', import.meta.url));
function checkDefinitions(program) {
  const input = JSON.stringify(program, (_, value) =>
    typeof value === 'bigint' ? JSON.rawJSON(value.toString()) : value);
  const verdict = execFileSync('jq', ['-L', fileURLToPath(new URL('../../../../fuma/', import.meta.url)),
    '-ces', 'include "вызовы"; if length==1 then .[0]|translation_check else error("Нужен один граф") end'],
    { input, encoding: 'utf8' });
  const result = JSON.parse(verdict);
  if (result.status === 'conflict') throw new Error(result.reason);
  require(result.status === 'checked' || result.status === 'dynamic', 'Нет результата типизации');
  const operands = execFileSync(constructorPath, ['проверить-операнды-выпуска', '-'], {
    cwd: fileURLToPath(new URL('../../../../', import.meta.url)), input, encoding: 'utf8'
  });
  require(operands === 'true', 'Нет подтверждения проверки операндов');
}

function emitProgram(program, entry, nestedOnly = false) {
  const first = program?.схема === 'fum.определение-оператора.1';
  const definitions = first ? [] : program?.определения;
  require((first ? !Object.hasOwn(program, 'определения') && !nestedOnly && !kernelLimits
                 : program?.схема === 'fum.определение-оператора.2') && program.шаги?.length === 1
    && program.шаги[0].оператор === 'вычислить-JSON' && program.правила?.length === 0
    && Array.isArray(definitions), 'Неподдерживаемая форма определения');
  names.clear();
  rootKey = JSON.stringify([program.идентификатор, program.версия]);
  require(definitions.length <= (kernelLimits ? 8 : 32), 'предел-определений');
  const locals = new Map();
  for (const definition of definitions) {
    require(kinds.has(definition.вход) && kinds.has(definition.выход), 'тип-определения');
    require(typeof definition.идентификатор === 'string' && Number.isSafeInteger(definition.версия)
      && definition.версия > 0 && definition.версия <= 1000000 && definition.идентификатор.length
      && Buffer.byteLength(definition.идентификатор) <= 128 && !/[\p{Cc}\p{Cf}]/u.test(definition.идентификатор),
      'Нет имени или версии вложенного определения');
    const key = JSON.stringify([definition.идентификатор, definition.версия]);
    require(key !== rootKey && !names.has(key), 'повтор-определения');
    const name = entry + '_local_' + names.size;
    names.set(key, name);
    locals.set(name, { definition, emitter: new Emitter() });
  }
  if (definitions.length) checkDefinitions(program);
  for (const local of locals.values()) {
    const d = local.definition;
    local.body = local.emitter.graph(d.граф, kinds.get(d.вход), 'fuma.граф-JSON.2', kinds.get(d.выход));
  }
  // Выпускаем вызываемые функции раньше вызывающих, включая неиспользованные ветви.
  function emitLocal(name) {
    const local = locals.get(name);
    if (local.height) return local.height;
    require(!local.active, 'цикл-определений');
    local.active = true;
    let height = 1;
    for (const target of local.emitter.calls) height = Math.max(height, 1 + emitLocal(target));
    require(!kernelLimits || height <= 4, 'предел-вызовов');
    source.push('static __attribute__((noinline, unused)) Value ' + name + '(Value input) {\n'
      + local.body + '\n}');
    local.height = height;
    return height;
  }
  for (const name of locals.keys()) emitLocal(name);
  const checkInput = !nestedOnly && entry === 'graph_main';
  if (checkInput) source.push('#include "структура-входа.h"');
  if (checkInput && Array.isArray(cases) && cases.some(row => Object.hasOwn(row, 'входJSON')))
    source.push('#include "вход-json.h"');
  if (!nestedOnly) source.push('static ' + (page ? '' : '__attribute__((noinline)) ') + 'Value ' + entry + '(Value input) {\n'
    + (checkInput ? '    if (!graph_walk_input(input)) return graph_error(GRAPH_STRUCTURE_ERROR);\n' : '')
    + new Emitter().graph(program.шаги[0].аргументы.граф, null, first ? 'fuma.граф-JSON.1' : 'fuma.граф-JSON.2') + '\n}');
}

if (ldml) {
  for (const [file, name] of [['лексика', 'lex'], ['выбор', 'select'], ['разрешить', 'resolve'],
    ['определение', 'field'], ['подпись', 'label']]) {
    emitProgram(read(process.argv[2] + '/' + file + '.json'), 'ldml_' + name);
  }
  const fixtures = new Emitter();
  fixtures.line('return ' + fixtures.data(read(process.argv[4])) + ';');
  source.push('static Value ldml_fixtures(void) {\n' + fixtures.lines.join('\n') + '\n}');
  source.push('#include "проверка-графов-ldml-a64.h"');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}

// Разбор и привязка истории используют один снимок исходника.
const programBytes = readFileSync(process.argv[2]);
const program = parse(programBytes.toString('utf8'));
const admission = execFileSync(constructorPath, ['проверить-допуск-выпуска', '-'], {
  input: JSON.stringify({
    назначение: new Map([
      ['--свёртка', 'свёртка'],
      ['--место-свёртки', 'место-свёртки'],
      ['--корень-экстремума', 'корень-экстремума']
    ]).get(process.argv[4]) ?? 'общий',
    имя: program.идентификатор,
    вложенные: (program.определения ?? []).map(definition => definition.идентификатор),
    отпечаток: siteDigest(programBytes)
  }), encoding: 'utf8'
});
require(admission === 'true', 'Нет подтверждения допуска готового выпуска');
if (raster) {
  // Тот же снимок, что у выпуска. Диагностика FUMA не попадает в поток исходника C.
  const copies = execFileSync(constructorPath,
    ['исполнить-план', 'fuma/packages/типизация/копирование-в-теле-графа.fuma'],
    { cwd: fileURLToPath(new URL('../../../../', import.meta.url)), input: programBytes, encoding: 'utf8' });
  require(/^(0|[1-9][0-9]*)$/.test(copies), 'Нет числа мест копирования префикса');
  if (copies !== '0') console.error('Возможное копирование префикса в свёртке. Число мест: ' + copies);
  if (process.env.FUMA_COPY_AUTO === '1') {
    const [paths, unresolved] = JSON.parse(execFileSync(constructorPath,
      ['исполнить-план', 'fuma/packages/типизация/пути-накопителя.fuma'],
      { cwd: fileURLToPath(new URL('../../../../', import.meta.url)), input: programBytes, encoding: 'utf8' }));
    require(typeof unresolved === 'boolean' && Array.isArray(paths) &&
      paths.every(path => Array.isArray(path) && path.every(i => Number.isSafeInteger(i) && i >= 0 && i <= 0xffffffff)),
      'Неверные пути накопителя для адресов арены');
    if (unresolved) {
      console.error('Часть путей накопителя не определена статически');
      source.unshift('#define FUMA_COPY_OBSERVE');
    }
    if (paths.length) source.unshift('#define FUMA_COPY_PATHS(X) ' + paths.map(path => 'X(' + path.join(',') + ')').join(' '));
  }
}
if (unixJournal) {
  emitProgram(program, "journal_next");
  emitProgram(read(new URL("../../../../fuma/packages/обратная-связь/исход-публикации.json", import.meta.url)), "publication_result");
  emitProgram(read(new URL("../../../../fuma/packages/обратная-связь/найти-операцию.json", import.meta.url)), "match_operation");
  emitProgram(read(new URL("../../../../fuma/packages/обратная-связь/проверить-причину.json", import.meta.url)), "check_cause");
  emitProgram(read(new URL("../../../../fuma/packages/обратная-связь/доступность-адреса.json", import.meta.url)), "address_status");
  emitProgram(read(new URL("../../../../fuma/packages/обратная-связь/делегировать.json", import.meta.url)), "delegate_budget");
  source.push('#include "решение-журнала.h"', '#include "журнал-unix.h"');
  process.stdout.write(source.join("\n") + "\n");
  process.exit(0);
}
if (page) {
  require(program.схема === 'fum.определение-оператора.1', 'Неподдерживаемая форма рецепта страницы');
  emitProgram(program, 'graph_main');
  source.push('#include "страница-linux-x86.h"');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
if (editor) {
  const dictionary = read(new URL('../../../../fuma/packages/правила-unicode/компоненты-keyboard.json', import.meta.url));
  const names = [...new Set(dictionary.строки.flatMap(([, components]) => components))].sort();
  const ids = new Map(names.map((name, i) => [name, 0x110000 + i]));
  const rows = dictionary.строки.filter(([, components]) =>
    components.length && !(components.length === 1 && components[0] === 'combined'));
  source.push('typedef struct { const char *bytes; uint32_t length, scalar, count; const uint32_t *ids; } KeyboardRow;');
  source.push('static const KeyboardRow keyboard_rows[] = {\n' + rows.map(([key, components]) => {
    const bytes = Buffer.from(key, 'utf8');
    const literal = [...bytes].map(byte => '\\' + byte.toString(8).padStart(3, '0')).join('');
    const scalar = [...key].length === 1 ? key.codePointAt(0) : 0x110000;
    return '    {"' + literal + '", ' + bytes.length + ', ' + scalar + ', ' + components.length +
      ', (const uint32_t[]){' + components.map(value => ids.get(value)).join(', ') + '}},';
  }).join('\n') + '\n};');
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/поиск-компонента-leap.json', import.meta.url)), 'editor_component_main');
  source.push('#include "графемы-редактора.h"');
  if (editorDisk) {
    emitProgram(read(new URL('../../../../fuma/packages/обратная-связь/продолжить-журнал.json', import.meta.url)), 'journal_next');
    source.push('#ifdef FUMA_TEST_C_BOUNDS\n#include "контроль-границ.h"\n#define edit_ranges baseline\n#else');
    emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/границы-правки.json', import.meta.url)), 'edit_bounds');
    source.push('#include "границы-правки.h"');
    source.push('#endif');
    source.push('#include "повтор-leap-диска.h"');
  }
}
if (editorDisk) {
  emitProgram(program, 'graph_main', true);
  const local = (id, version) => names.get(JSON.stringify([id, version]));
  const callbacks = [
    local('архивный-переход-редактора', 1), local('выбрать-лист-на-холсте', 1),
    local('аккорд-переноса-строки', 2), local('листы-и-холст', 1),
  ];
  require(callbacks.every(Boolean), 'Не заданы переходы редактора, листов, холста и аккорда для повтора');
  const keyboard = file => read(new URL('../../../../fuma/packages/раскладка-клавиатуры/' + file, import.meta.url));
  const setup = new Emitter();
  const input = setup.data({
    память: {номер: 0, текст: '', начало: 0, конец: 0},
    поиск: null, последний: null, событие: null, назначение: null,
    команды: keyboard('команды-leap.json'), раскладка: keyboard('латиница.json'),
  });
  const result = setup.value('replay_leap_disk(disk, ' + input + ', ' + callbacks.join(', ') + ', &state)');
  setup.line('return failed || stage_leap_snapshot(disk, ' + result + ', state);');
  source.push('static int leap_replay_one(unsigned char *disk) {\n    LeapSheetState state;\n'
    + setup.lines.join('\n') + '\n}');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
function emitUTF8() {
    emitProgram(read(new URL('../../../../fuma/packages/строки-fumos/определение.json', import.meta.url)), 'utf8_main');
}
if (raster) emitUTF8();
if (process.argv[4] === '--растр-окна') emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/разделение-окна.fuma', import.meta.url)), 'window_main');
if (process.argv[4] === '--растр-окна') emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/прокрутка-листа.fuma', import.meta.url)), 'scroll_main');
if (process.argv[4] === '--навигация-листа') emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/навигация-листа.fuma', import.meta.url)), 'navigation_main');
if (process.argv[4] === '--растр-окна') {
  for (const [file, entry] of [
    ['текстовый-буфер/масштаб-холста', 'canvas_scale_main'],
    ['клавиатурный-тренажёр/отметки-правки', 'typing_times_main'],
    ['клавиатурный-тренажёр/скорость-строки', 'typing_speed_main'],
    ['клавиатурный-тренажёр/полоса-скорости', 'typing_lane_main'],
    ['клавиатурный-тренажёр/шаг-набора', 'typing_step_main'],
    ['клавиатурный-тренажёр/образец-набора', 'typing_sample_main'],
    ['клавиатурный-тренажёр/показатели-набора', 'typing_report_main']
  ]) emitProgram(parse(execFileSync(constructorPath, [
    'развернуть-исходник', 'fuma/packages/' + file + '.fuma', '--без-вм'
  ], { cwd: fileURLToPath(new URL('../../../../', import.meta.url)), encoding: 'utf8' })), entry);
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/маршрут-касания.fuma', import.meta.url)), 'contact_main');
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/переход.json', import.meta.url)), 'edit_main');
  const keyboardURL = file => new URL('../../../../fuma/packages/раскладка-клавиатуры/' + file, import.meta.url);
  const keyboard = file => read(keyboardURL(file));
  // В оформлении разрешена дробная геометрия. В граф идут только строки подписей.
  const labels = JSON.parse(readFileSync(keyboardURL('keyboard-macos.json'), 'utf8')).подписи;
  require(labels && typeof labels === 'object' && !Array.isArray(labels) &&
    Object.values(labels).every(label => typeof label === 'string'), 'Ожидался словарь подписей клавиш');
  emitProgram(keyboard('keyboard-macos.fuma'), 'key_rect_main');
  emitProgram(keyboard('определение.json'), 'layout_main');
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/маршрут-клавиши.json', import.meta.url)), 'key_main');
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/поиск-leap.json', import.meta.url)), 'leap_main');
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/маршрут-command-keyboard.json', import.meta.url)), 'route_main');
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/композиция-keyboard.json', import.meta.url)), 'compose_main');
  const dictionary = read(new URL('../../../../fuma/packages/правила-unicode/компоненты-keyboard.json', import.meta.url)).строки;
  const signs = new Map(dictionary.map(([s, parts]) => [parts.join(','), s]));
  const symbols = new Map(['×','÷','−','·','«','»'].map(s => [s,[s,30,30]]));
  for (const [base, parts] of dictionary) {
    if (!/^[a-z0-9]$/.test(base)) continue;
    for (const [level, baseline] of [['superscript',19],['subscript',35]]) {
      const sign = signs.get([...parts,level].join(','));
      if (!sign) continue;
      if ([...sign].length !== 1) throw Error('Ожидался один скаляр индекса');
      symbols.set(sign, /[0-9]/.test(base) ? [sign,30,30] : [base,19,baseline]);
    }
  }
  if (process.argv[5] === '--символы-листа') {
    process.stdout.write([...symbols].map(([sign,spec]) =>
      [sign.codePointAt(0),...spec].join(' ')).join('\n')+'\n');
  }
  const rows = dictionary.filter(([sign]) => /^[ -~А-Яа-яЁё]$/u.test(sign) || symbols.has(sign));
  for (const [name, data] of [
    ['sheet_layout', keyboard('латиница.json')],
    ['sheet_option', Object.fromEntries(Object.entries(keyboard('опция-keyboard.json'))
      .map(([hid, action]) => [hid, action.текст]))],
    ['sheet_labels', labels],
    ['sheet_commands', read(new URL('../../../../fuma/packages/раскладка-клавиатуры/команды-leap.json', import.meta.url))],
    ['sheet_signs', Object.fromEntries(rows.map(([s, parts]) => [parts.join(','), s]))],
    ['sheet_components', Object.fromEntries(rows.map(([s, parts]) => [String(s.codePointAt(0)), parts]))]
  ]) {
    const table = new Emitter();
    table.line('return ' + table.data(data) + ';');
    source.push('static Value ' + name + '(void) {\n' + table.lines.join('\n') + '\n}');
  }
  for (const [file, entry] of [['выбор-указателем','pick_main'], ['метки-курсора','marks_main'], ['контур-метки-вставки','caret_main']])
    emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/' + file + '.json', import.meta.url)), entry);
}
const saveStream = process.argv[4] === '--сохранить-поток';
const loadStream = process.argv[4] === '--продолжить-поток';
if (saveStream || loadStream) {
  require(cases.length === 1 && Array.isArray(cases[0].поток) && Array.isArray(cases[0].вход) &&
    cases[0].вход.length > 0 && cases[0].вход.length <= 512, 'Нужен один поток с состоянием до 4096 байт');
}
const guestPage = process.argv[4] === '--страница-повтора';
const replayMemory = guestPage || process.argv[4] === '--повтор-памяти';
if (replayMemory) {
  emitProgram(read(new URL('../../../../fuma/packages/внимание/границы-чтения.fuma', import.meta.url)), 'replay_main');
}
const rasterLayout = raster &&
  program.идентификатор === 'разложить-абзацы-бустрофедона' && program.версия === 1;
if (rasterLayout && process.argv[4] === '--растр-окна') {
  emitProgram(read(new URL('../../../../fuma/packages/текстовый-буфер/бустрофедон.fuma', import.meta.url)), 'window_layout_reserve');
  source.push('#define FUMA_WINDOW_LAYOUT_RESERVE');
}
emitProgram(program, rasterLayout ? 'fuma_layout_rows' : 'graph_main');
if (rasterLayout) source.push('#include "приём-раскладки-a64.h"');
const assembleSnapshots = process.argv[4] === '--сборка-снимков';
const streamSnapshot = assembleSnapshots || process.argv[4] === '--цепочка-приёма';
const retrySnapshot = streamSnapshot || process.argv[4] === '--повтор-приёма';
if (retrySnapshot) {
  const handler = read(process.argv[5]);
  require(program.идентификатор === 'приём-значения-порциями' && program.версия === 1
    && handler.идентификатор === 'повтор-приёма-снимка' && handler.версия === 1,
    'Нужны приём снимка и обработчик его повтора');
  emitProgram(handler, 'retry_snapshot');
  source.push('#include "повтор-приёма-a64.h"');
}
if (streamSnapshot) {
  const next = read(process.argv[6]);
  require(next.идентификатор === 'продолжение-приёма-снимка' && next.версия === 1,
    'Нужно продолжение приёма снимка');
  emitProgram(next, 'continue_snapshot');
  if (assembleSnapshots) {
    require(Array.isArray(cases) && cases.every(row => Object.keys(row).length === 2 &&
      Object.hasOwn(row, "вход") && Object.hasOwn(row, "ожидание")), "Нужны прямые примеры снимков");
    const start = read(process.argv[7]), finish = read(process.argv[8]);
    require(start.идентификатор === 'начало-приёма-снимка' && start.версия === 1 &&
      finish.идентификатор === 'сборка-принятых-снимков' && finish.версия === 1,
      'Нужны начало приёма и сборка принятых снимков');
    emitProgram(start, 'start_snapshots');
    emitProgram(finish, 'finish_snapshots');
    source.push('#define FUMA_ASSEMBLE_SNAPSHOTS');
  }
  source.push('#include "цепочка-приёма-a64.h"');
}
if (translatorDisk) {
  source.push('#include "страница-транслятора.h"');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
if (httpInput) {
  require(program.идентификатор === 'границы-http' && program.версия === 4, 'Нужны границы-http версии 4');
  for (const [file, name] of [['статус', 'http_status'], ['ответ', 'http_answer'], ['запрос', 'http_request'],
                             ['заголовок', 'http_title'], ['метки', 'http_marks']])
    emitProgram(read(new URL('../../../../fuma/packages/браузер/' + file + '.fuma', import.meta.url)), name);
  for (const [file, entry] of [['состояние-суффикса-html', 'http_suffix'], ['границы-совпадения-html', 'http_match'],
                               ['представители-переходов-html', 'http_representatives']])
    emitProgram(parse(execFileSync(constructorPath, [
      'развернуть-исходник', 'fuma/packages/браузер/' + file + '.fuma', '--без-вм'
    ], { cwd: fileURLToPath(new URL('../../../../', import.meta.url)), encoding: 'utf8' })), entry);
  source.push('#include "ответ-http.h"');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
const secondPage = process.argv[4] === '--обновить-вторую-страницу';
const receipts = process.argv[4] === '--продолжить-команды';
if (receipts) {
  emitProgram(read(new URL('../../../../fuma/packages/источники-состояния/два-вклада/продолжить-команды.fuma', import.meta.url)), 'prefix_step');
  source.push(`
int fuma_command_position(const volatile int64_t *commands) {
  const volatile int64_t *copies = commands + 512;
  int position = 0;
  for (int i = 0; i < 169; ++i) {
    cursor = failed = 0;
    Value row = reserve(ARRAY, 8);
    if (failed) return -1;
    Value *p = cells + row.data;
    p[0] = (Value){position,0,INT};
    p[1] = (Value){i,0,INT};
    for (int j = 0; j < 3; ++j) {
      p[2+j] = (Value){commands[3*i+j],0,INT};
      p[5+j] = (Value){copies[3*i+j],0,INT};
    }
    Value next = prefix_step(row);
    if (failed || next.kind != INT || (uint64_t)next.data > 169) return -1;
    position = (int)next.data;
  }
  for (int i = 3*169; i < 512; ++i) if (copies[i]) return -1;
  return position;
}`);
}
const inbox = receipts || process.argv[4] === '--поток-команд';
const selectPage = inbox || process.argv[4] === '--согласовать-страницы';
const diskEvent = selectPage || secondPage || process.argv[4] === '--применить-событие';
const updateSnapshot = diskEvent || process.argv[4] === '--обновить-снимок';
if (updateSnapshot || process.argv[4] === '--продолжить-снимок') {
  const n = cases?.длина, events = cases?.поток;
  const command = selectPage && !inbox && cases?.команда !== undefined;
  require(Number.isInteger(n) && n > 0 && n <= 256 && Object.keys(cases).length === (command ? 3 : 2) &&
    (!command || (Array.isArray(cases.команда) && cases.команда.length === 2 && cases.команда.every(Number.isSafeInteger))) &&
    (diskEvent ? Number.isInteger(cases.длинаСобытия) && cases.длинаСобытия > 0 && cases.длинаСобытия <= 512 :
    Array.isArray(events) && events.length > 0 && events.every(event =>
      Array.isArray(event) && event.length > 0 && event.length === events[0].length &&
      event.every(Number.isSafeInteger))), 'Нужны длина состояния и последовательность событий');
  const body = new Emitter();
  body.line('if (capacity != ' + (diskEvent ? 8192 : 4096) + ') return 2;');
  const base = secondPage ? 512 : 0;
  const other = 512 - base;
  body.line('for (unsigned j=' + n + '; j<512; ++j) if (saved[' + base + '+j]) return 3;');
  body.line('cursor = failed = 0;');
  const state = body.value('reserve(ARRAY, ' + n + ')');
  body.line('if (failed) return 1;');
  body.line('for (unsigned j=0; j<' + n + '; ++j) cells[' + state + '.data+j] = (Value){saved[' + base + '+j],0,INT};');
  if (diskEvent) {
    const size = cases.длинаСобытия;
    body.line('for (unsigned j=' + size + '; j<512; ++j) if (saved[' + other + '+j]) return 3;');
    const event = body.value('reserve(ARRAY, ' + size + ')');
    body.line('if (failed) return 1;');
    body.line('for (unsigned j=0; j<' + size + '; ++j) cells[' + event + '.data+j] = (Value){saved[' + other + '+j],0,INT};');
    if (selectPage) {
      const input = inbox ? body.value('reserve(ARRAY, 2)') : command ? body.data(cases.команда) : null;
      body.line('Value pair = reserve(ARRAY, ' + (command || inbox ? 3 : 2) + '); if (failed) return 1;');
      body.line('cells[pair.data] = ' + state + '; cells[pair.data+1] = ' + event + ';');
      if (inbox) body.line('for (unsigned j=0; j<2; ++j) cells[' + input + '.data+j] = (Value){message[j],0,INT};');
      if (command || inbox) body.line('cells[pair.data+2] = ' + input + ';');
      body.line('Value result = graph_main(pair);');
      body.line('if (failed || result.kind != ARRAY || result.count != 2) return 1;');
      body.line('Value page = cells[result.data], data = cells[result.data+1];');
      body.line('if (page.kind != INT || (uint64_t)page.data > 1 || data.kind != ARRAY ||');
      body.line('    data.count != (page.data ? ' + size + ' : ' + n + ')) return 1;');
      body.line('volatile int64_t *to = saved + 512 * page.data; int changed = 0;');
      body.line('for (unsigned j=0; j<data.count; ++j) {');
      body.line('    Value v = cells[data.data+j]; if (v.kind != INT) return 1;');
      body.line('    changed |= to[j] != v.data;');
      body.line('}');
      body.line('if (!changed) return 10;');
      body.line('for (unsigned j=0; j<data.count; ++j) to[j] = cells[data.data+j].data;');
      body.line('return 8 + (int)page.data;');
    } else body.line('if (stream_step(' + state + ', ' + event + ')) return 1;');
  } else {
    const stream = body.data(events);
    body.line('if (failed) return 1;');
    body.line('for (unsigned i=0; i<' + events.length + '; ++i) if (stream_step(' + state +
      ', cells[' + stream + '.data+i])) return 1;');
  }
  if (!selectPage) {
    const offset = updateSnapshot ? base : n;
    body.line('for (unsigned j=0; j<' + n + '; ++j) saved[' + offset + '+j] = cells[' + state + '.data+j].data;');
    body.line('return 0;');
    source.push('#include "поток-целых.h"');
  }
  source.push('int ' + (inbox ? 'fuma_check_graph_message' : 'fuma_check_graph_write') + '(volatile int64_t *saved, uint32_t capacity' +
    (inbox ? ', const volatile int64_t *message' : '') + ') {\n' +
    body.lines.join('\n') + '\n}');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
const fumaTests = process.argv[4] === '--тесты-fuma';
if (fumaTests) {
  require(Array.isArray(cases) && cases.length > 0 && cases.length <= 254 &&
    cases.every(row => row && Object.hasOwn(row, 'вход') && Object.hasOwn(row, 'ожидание') &&
      Object.keys(row).length === 2), 'Нужны от 1 до 254 пар входа и ожидания');
  emitProgram(read(new URL('../../../../fuma/packages/сверка-результата-теста/определение.json',
    import.meta.url)), 'fuma_assert');
  emitProgram(read(new URL('../../../../fuma/packages/сверка-результата-теста/шаг-набора.fuma',
    import.meta.url)), 'fuma_test_step');
}
if (unixStream || (Array.isArray(cases) && cases.some(row => Object.hasOwn(row, 'поток'))))
  source.push('#include "поток-целых.h"');
if (unixStream) {
  emitProgram(read(new URL('../../../../fuma/packages/обратная-связь/принять-событие.json', import.meta.url)), 'receive_event');
  emitProgram(read(new URL("../../../../fuma/packages/поток-codex/измерения.json", import.meta.url)), "measure_stream");
  source.push('#include "ввод-unix.h"');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
require(streaming || graphemeProperty || (Array.isArray(cases) && cases.length > 0),
  'Ожидались независимые входы и ответы');

if (streaming || graphemeProperty) {
  if (graphemeProperty) {
    source.push('#ifdef FUMA_A64_EDITOR_GRAPHEMES');
    emitProgram(read(new URL('../../Операторы/Лингвистика/Транслитерация-строки/глифы.fuma', import.meta.url)), 'sheet_forms');
    source.push('#endif');
    emitUTF8();
    emitProgram(read(new URL('../../../../fuma/packages/правила-unicode/графемы.json', import.meta.url)), 'segment_main');
    emitProgram(read(new URL('../../../../fuma/packages/правила-unicode/поток-графем.json', import.meta.url)), 'segment_stream_main');
    emitProgram(read(new URL('../../../../fuma/packages/правила-unicode/выбрать-кадр.json', import.meta.url)), 'catalog_main');
    emitProgram(read(new URL('../../../../fuma/packages/правила-unicode/нормализация.json', import.meta.url)), 'normalization_tables_main');
    emitProgram(normalizationStream(lazyPair), 'normalization_main');
    for (const [name, values] of [['gcb_number',gcb], ['incb_number',incb]]) {
      const branches = Object.entries(values).map(([label, index]) =>
        'if (same_text(value, text(' + JSON.stringify(label) + ', ' + label.length + '))) return ' + index + ';');
      source.push('static int ' + name + '(Value value) {\n' + branches.join('\n') + '\nreturn -1;\n}');
    }
  }
  source.push(graphemeProperty ? '#include "свойства-ucd-a64.h"' : '#include "поток-ucd-a64.h"');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}

const test = new Emitter();
if (process.argv[4] === '--индекс-выбора') {
  require(program.идентификатор === 'уточнить-выбор' && program.версия === 1 &&
    Array.isArray(cases) && cases.length === 2 && Array.isArray(cases[1]) &&
    cases[1].length <= 65535, 'Нужен запрос выбора');
  test.line('cursor = failed = 0;');
  const input = test.data(cases);
  test.line('if (failed) return 1;');
  test.line('Value answer = graph_main(' + input + ');');
  test.line('if (failed || answer.kind != ARRAY || answer.count > 1) return 1;');
  test.line('if (!answer.count) return 65536;');
  test.line('Value index = cells[answer.data];');
  test.line('if (index.kind != INT || index.data < 0 || index.data >= ' + cases[1].length + ') return 1;');
  test.line('return 65537 + (int)index.data;');
  source.push('int fuma_choice(void) {\n' + test.lines.join('\n') + '\n}');
  process.stdout.write(source.join('\n\n') + '\n');
  process.exit(0);
}
// Образ неизменяемого снимка. В ячейках гостя живёт только текущая запись.
function dependencyInput(row, index) {
  const {снимокСвязей: snapshot, запросыСвязей: requests, вход: input} = row;
  const object = x => x !== null && typeof x === 'object' && !Array.isArray(x);
  const strings = x => Array.isArray(x) && x.every(item => typeof item === 'string');
  const archive = snapshot === 'FUMOBS01';
  const disk = archive || snapshot === 'диск';
  if (archive) source.push('#include "архив-вызовов.h"');
  require(object(input) && strings(requests) && (disk || (object(snapshot) && Object.values(snapshot).every(strings))),
    'Нужны снимок связей и последовательность запросов');
  const target = Object.hasOwn(input, 'состояние') ? input.состояние : input;
  require(object(target) && !Object.hasOwn(target, 'связи'), 'Ожидался один источник связей');
  const reader = new Emitter();
  reader.line('Value *state = context;');
  reader.line('if (state[0].count == 0 || !same_text(cells[state[0].data], key)) { state[1].kind = INVALID; return invalid(); }');
  reader.line('++state[0].data; --state[0].count;');
  let capacity = 0;
  for (const [key, parents] of Object.entries(disk ? {} : snapshot)) {
    capacity = Math.max(capacity, parents.length);
    reader.block('if (same_text(key, ' + symbol(key) + '))', () => {
      parents.forEach((name, i) => reader.line('cells[state[1].data+' + i + '] = ' + symbol(name) + ';'));
      reader.line('return (Value){state[1].data, ' + parents.length + ', ARRAY};');
    });
  }
  reader.line(archive ? 'return obs_get(key, state[1]);' :
    disk ? 'return dependency_page(state[2], key, state[1], 0);' : 'return (Value){0, 0, NIL};');
  source.push('static Value read_links_' + index + '(void *context, Value key) {\n' +
    reader.lines.join('\n') + '\n}');
  const expected = test.data(requests);
  if (disk) {
    require(cases.length === 1 && !saveStream && !guestPage, 'Для диска связей нужна одна проверка без записи');
    if (archive) {
      require(typeof target.корень === 'string', 'Для архива нужен адрес последнего вызова');
      const program = row.программаПреобразования;
      require(program === undefined || typeof program === 'string', 'Нужны байты программы преобразования');
      const allowed = program === undefined ? '(Value){0,0,NIL}' : symbol(program);
      test.line('if (!obs_open((const uint8_t *)saved, capacity, ' + allowed + ') || !same_text(obs_name(selected_version), ' + symbol(target.корень) + ')) return 254;');
      test.line('uint32_t width = OBS_PARENT_LIMIT;');
    } else {
      test.line('Value page = text((const void *)saved, capacity), empty = {0, 0, NIL};');
      test.line('uint32_t width = 0;');
      test.line('if (dependency_page(page, empty, empty, &width).kind == INVALID) return 254;');
    }
  }
  const buffer = 'reserve(ARRAY, ' + (disk ? 'width' : capacity) + ')';
  test.line('Value link_state[] = {' + expected + ', ' + buffer + (disk && !archive ? ', page' : '') + '};');
  test.line('if (failed) return 255;');
  if (Object.hasOwn(row, 'прямыеСвязи')) {
    require(archive && object(row.прямыеСвязи), 'Для проверки прямых связей нужен архив');
    for (const [address, parents] of Object.entries(row.прямыеСвязи)) {
      require(strings(parents), 'Ожидался список адресов родителей');
      const wanted = test.data(parents);
      test.line('if (failed || !equal(obs_get(' + symbol(address) + ', link_state[1]), ' + wanted + ')) return 253;');
    }
  }
  test.line('ValueLookup links = {LOOKUP_BORROWED_TEXT_ARRAY, link_state, read_links_' + index + '};');
  const lookup = test.value('(Value){(intptr_t)&links, 0, LOOKUP}');
  const linked = test.object({...target, связи: null}, (value, key) => key === 'связи' ? lookup : test.data(value));
  return target === input ? linked : test.object(input, value => value === target ? linked : test.data(value));
}
if (fumaTests) test.line('Value first_failure = {0, 0, INT};');
if (guestPage) {
  require(cases.length > 0 && cases.length <= 256, "Набор страниц превышает 1 МиБ");
  // Сначала проверяем весь диапазон. До успеха всех вычислений страницы не меняются.
  test.line('#ifdef FUMA_VZ_STREAM');
  test.line('volatile uint8_t *base = (volatile uint8_t *)saved;');
  test.line('#else');
  test.line('volatile uint8_t *base = (volatile uint8_t *)0x45000000;');
  test.line('#endif');
  test.line('#ifdef FUMA_CAPTURE_PAGE');
  test.line('uint8_t pending[' + cases.length + '][7];');
  test.line('for (unsigned i=0;i<' + cases.length * 4096 + ';i++) if (base[i]) return 2;');
  test.line('#elif defined(FUMA_REPLAY_OUTPUT)');
  test.line('volatile uint8_t *output = base + ' + cases.length * 4096 + ';');
  test.line('for (unsigned i=0;i<4096;i++) if (output[i]) return 2;');
  test.line('uint8_t computed[' + cases.length + '][5];');
  test.line('#endif');
  const addresses = new Set();
  const pair = x => Array.isArray(x) && x.length === 2 && x.every(v => Number.isInteger(v) && v >= 0 && v <= 255);
  for (const row of cases) {
    require(pair(row.адрес) && pair(row.вход) && row.ожидание === 1 && !Object.hasOwn(row, "поток") &&
      !Object.hasOwn(row, "отказ") && Array.isArray(row.эталон) && row.эталон.length === 1 &&
      Array.isArray(row.эталон[0]) && row.эталон[0].length === 2 &&
      JSON.stringify(row.эталон[0][0]) === JSON.stringify(row.адрес) &&
      Array.isArray(row.эталон[0][1]) && row.эталон[0][1].length === 3 &&
      row.эталон[0][1].every(v => Number.isInteger(v) && v >= 0 && v <= 255), "Неверная форма страницы FUM1");
    const key = JSON.stringify(row.адрес);
    require(!addresses.has(key), "Повтор адреса FUM1");
    addresses.add(key);
  }
}
cases.forEach((row, index) => {
  const mode = ['блоки', 'серия', 'сеанс'].find(key => Object.hasOwn(row, key));
  const series = mode === 'серия';
  const runner = {блоки: 'run_document', серия: 'run_series', сеанс: 'run_session'}[mode];
  if (mode) {
    require(row[mode] === true && Object.keys(row).length === 3 &&
      !Object.hasOwn(row, 'поток') && !guestPage, 'Неверный пример потока блоков');
  }
  if (Object.hasOwn(row, 'послеСобытий')) {
    require(loadStream && Number.isSafeInteger(row.послеСобытий) &&
      row.послеСобытий > 0 && row.послеСобытий <= row.поток.length,
      'Недопустимая граница повтора потока');
  }
  if (Object.hasOwn(row, 'сИсторией')) {
    require(row.сИсторией === true && (saveStream || loadStream) &&
      (saveStream ? row.поток.length > 0 : Object.hasOwn(row, 'послеСобытий')) &&
      typeof program.идентификатор === 'string' && program.идентификатор.length > 0 &&
      Number.isSafeInteger(program.версия), 'Неверный режим истории потока');
  }
  const refuses = Object.hasOwn(row, 'отказ');
  const error = fixtureErrors.get(row.отказ);
  const rawJSON = Object.hasOwn(row, 'входJSON');
  if (rawJSON) require((typeof row.входJSON === 'string' || (Array.isArray(row.входJSON) &&
    row.входJSON.every(x => Number.isInteger(x) && x >= 0 && x <= 255))) && !Object.hasOwn(row, 'вход') &&
    Object.keys(row).length === 2 && !guestPage && !mode, 'Неверный пример исходного JSON');
  require((rawJSON || Object.hasOwn(row, 'вход')) && (refuses ? error : Object.hasOwn(row, 'ожидание')), 'Неполный эталон');
  test.block('', () => {
    test.line('cursor = 0;');
    test.line('failed = 0;');
    if (Object.hasOwn(row, 'байтыСеанса')) {
      require(row.байтыСеанса === true && !refuses && Object.keys(row).length === 3 &&
        Array.isArray(row.вход) && row.вход.length === 3 && Array.isArray(row.вход[2]),
        'Нужны порции байтов сеанса');
      const chunks = row.вход[2].map(bytes => {
        if (typeof bytes === 'string') return test.atom(bytes);
        require(Array.isArray(bytes) && bytes.every(x => Number.isInteger(x) && x >= 0 && x <= 255),
          'Ожидались байты сеанса');
        return test.value(byteLiteral(bytes));
      });
      const input = test.collection('ARRAY', [test.data(row.вход[0]), test.data(row.вход[1]),
        test.collection('ARRAY', chunks, chunks.length)], 3);
      const expected = test.data(row.ожидание);
      test.line('if (!check_byte_session(' + input + ', ' + expected + ', graph_main)) return ' + (index + 1) + ';');
      return;
    }
    if (guestPage) {
      test.line('#if defined(FUMA_CAPTURE_PAGE) == defined(FUMA_REPLAY_PAGE)');
      test.line('#error invalid_page_mode');
      test.line('#endif');
      test.line('#ifdef FUMA_CAPTURE_PAGE');
      test.line('uint8_t *payload = pending[' + index + '];');
      [...row.вход, ...row.адрес].forEach((v, i) => test.line('payload[' + i + '] = ' + v + ';'));
      test.line('#else');
      test.line('const volatile uint8_t *page = base + ' + index * 4096 + ';');
      test.line('const volatile uint8_t *payload = page+4;');
      test.line("if (page[0]!='F' || page[1]!='U' || page[2]!='M' || page[3]!='1' || page[6]!=" + row.адрес[0] + " || page[7]!=" + row.адрес[1] + ") return 2;");
      test.line('#endif');
    }
    const lookup = Object.hasOwn(row, 'снимокСвязей') || Object.hasOwn(row, 'запросыСвязей');
    if (assembleSnapshots) {
      require(!rawJSON && !lookup && Array.isArray(row.вход) && row.вход.length === 3 &&
        Number.isSafeInteger(row.вход[0]) && row.вход[0] >= 0 &&
        Number.isSafeInteger(row.вход[1]) && row.вход[1] > 0 && Array.isArray(row.вход[2]),
        'Нужны бюджет, ширина и снимки');
      const [budget, width, blocks] = row.вход;
      row = {...row, вход: [budget, width, blocks.map(block => {
        require(typeof block === 'string' && block.length && block.isWellFormed(), 'Нужен непустой снимок UTF-8');
        const bytes = Buffer.from(block, 'utf8');
        return [createHash('sha256').update(bytes).digest('base64'), block, bytes.length];
      })]};
    }
    const input = rawJSON ? test.value('graph_json_input(' + byteLiteral(Buffer.from(row.входJSON)) + ')')
      : lookup ? dependencyInput(row, index) : test.data(row.вход);
    if (Object.hasOwn(row, 'поток')) {
      require(!refuses && Array.isArray(row.вход) && row.вход.every(Number.isSafeInteger) &&
        Array.isArray(row.поток) && (row.поток.every(Number.isSafeInteger) ||
          row.поток.every(item => Array.isArray(item) && item.length > 0 &&
            item.length === row.поток[0].length && item.every(Number.isSafeInteger))),
        'Нужны целые состояния и однородный поток чисел либо векторов');
      const split = Object.hasOwn(row, 'послеСобытий') ? row.послеСобытий : 0;
      let history = [];
      if (row.сИсторией) {
        const count = saveStream ? row.поток.length : split;
        const width = Array.isArray(row.поток[0]) ? row.поток[0].length : 0;
        const name = Array.from(program.идентификатор, c => c.codePointAt(0));
        const digest = createHash('sha256').update(programBytes).digest();
        const words = Array.from({ length: digest.length / 8 }, (_, j) =>
          '(int64_t)0x' + digest.readBigUInt64LE(8 * j).toString(16) + 'ULL');
        require(6 + words.length + name.length + 2 * row.вход.length + count * (width || 1) <= 512,
          'История потока не помещается в лист');
        history = [0x32534846, row.вход.length, count, width, program.версия, name.length,
          ...name, ...row.вход, ...row.поток.slice(0, count).flat(), ...words];
        test.line('static const int64_t history[] = {' + history.join(',') + '};');
      }
      const stream = test.data(row.поток);
      const applyEvents = (from, to) => {
        const i = fresh();
        test.line('if (failed) return ' + (index + 1) + ';');
        test.block('for (uint32_t ' + i + '=' + from + '; ' + i + '<' + to + '; ++' + i + ')', () => {
          test.line('if (stream_step(' + input + ', cells[' + stream + '.data + ' + i + '])) return ' + (index + 1) + ';');
        });
      };
      if (split) applyEvents(0, split);
      if (saveStream || loadStream) {
        test.line('#ifndef FUMA_VZ_STREAM');
        test.line('volatile int64_t *saved = (volatile int64_t *)0x45000000;');
        test.line('#endif');
        test.line('if (failed) return 2;');
        const used = loadStream ? row.вход.length : 0;
        test.line('for (unsigned j=' + (used + (loadStream ? history.length : 0)) + ';j<512;j++) if (saved[j]) return 3;');
        if (loadStream) {
          if (history.length) test.line('for (unsigned j=0;j<' + history.length + ';j++) if (saved[' + used + '+j] != history[j]) return 3;');
          test.line('for (unsigned j=0;j<' + used + ';j++) {');
          test.line('int64_t value = saved[j];');
          test.line('Value *slot = &cells[' + input + '.data+j];');
          test.line('if (value != slot->data) return 3;');
          test.line('slot->data = value;');
          test.line('}');
        }
      }
      applyEvents(split, row.поток.length);
      const expected = test.data(row.ожидание);
      test.line('if (failed || !equal(' + input + ', ' + expected + ')) return ' + (index + 1) + ';');
      if (saveStream) {
        if (history.length) test.line('for (unsigned j=0;j<' + history.length + ';j++) saved[' + row.вход.length + '+j] = history[j];');
        test.line('for (unsigned j=0;j<' + row.вход.length + ';j++) saved[j] = cells[' + input + '.data+j].data;');
      }
      return;
    }
    if (siteSources) test.line(input + '.origin = FUMA_INPUT;');
    let argument = input;
    let snapshot;
    const fault = guestPage ? 2 : index + 1;
    if (replayMemory) {
      require(!refuses && Array.isArray(row.адрес) && Array.isArray(row.эталон), 'Нужен снимок памяти');
      const array = (...items) => test.collection('ARRAY', items, items.length);
      const address = test.data(row.адрес);
      const pages = test.data(row.эталон);
      if (guestPage) {
        test.line('if (failed) return 2;');
        test.line('for (int i=0;i<2;i++) cells[' + input + '.data+i].data = payload[i];');
      }
      snapshot = array(input, address, pages);
      test.line('if (failed) return ' + fault + ';');
      test.line('const uint32_t floor = cursor;');
      const bytes = test.value('replay_main(' + input + ')');
      test.line('if (failed || ' + bytes + '.kind != ARRAY || ' + bytes + '.data < floor) return ' + fault + ';');
      if (guestPage) {
        test.line('if (' + bytes + '.count != 3) return 2;');
        test.line('for (int i=0;i<3;i++) {');
        test.line('Value v = cells[' + bytes + '.data+i];');
        test.line('if (v.kind != INT || v.data < 0 || v.data > 255) return 2;');
        test.line('#ifdef FUMA_REPLAY_OUTPUT');
        test.line('computed[' + index + '][2+i] = (uint8_t)v.data;');
        test.line('#endif');
        test.line('}');
        // При создании эталон берётся из задания, при повторе — из сохранённой страницы.
        test.line('#ifdef FUMA_REPLAY_PAGE');
        test.line('for (int i=0;i<3;i++) cells[cells[cells[' + pages + '.data].data+1].data+i].data = payload[4+i];');
        test.line('#else');
        test.line('for (int i=0;i<3;i++) payload[4+i] = cells[' + bytes + '.data+i].data;');
        test.line('#endif');
      }
      argument = array(array(address), pages, array(array(address, bytes)));
    }
    if (series && refuses) test.line('const uint32_t before_series = cursor;');
    const result = test.value(runner ? 'run_blocks(' + argument + ', graph_main, ' + runner + ')'
      : (rawJSON ? 'failed ? ' + input + ' : ' : '') + (assembleSnapshots ? 'assemble_snapshots(' : streamSnapshot ? 'snapshot_stream(' : retrySnapshot ? 'receive_snapshot(' : 'graph_main(') + argument + ')');
    if (lookup) test.line('if (link_state[0].count || link_state[1].kind == INVALID) return 255;');
    if (series && refuses) test.line('if (cursor != before_series) return ' + (index + 1) + ';');
    if (replayMemory) {
      const original = test.data([row.вход, row.адрес, row.эталон]);
      if (guestPage) {
        test.line('if (failed) return 2;');
        test.line('for (int i=0;i<2;i++) cells[cells[' + original + '.data].data+i].data = payload[i];');
        test.line('#ifdef FUMA_REPLAY_PAGE');
        test.line('for (int i=0;i<3;i++) cells[cells[cells[cells[' + original + '.data+2].data].data+1].data+i].data = payload[4+i];');
        test.line('#endif');
      }
      test.line('if (failed || !equal(' + snapshot + ', ' + original + ')) return ' + fault + ';');
    }
    if (refuses) {
      test.line('if (failed != ' + error + ' || ' + result + '.kind != INVALID) return ' + (index + 1) + ';');
    } else if (raster && !fumaTests && Array.isArray(row.ожидание)) {
      // Привязка эталона к арене ARM64. Результат живёт до конца проверки,
      // очередной элемент эталона нужен только на время одного equal.
      test.line(`if (failed || ${result}.kind != ARRAY || ${result}.count != ${row.ожидание.length}) return ${index + 1};`);
      if (row.ожидание.length) test.line('const uint32_t expected_start = cursor;');
      row.ожидание.forEach((item, position) => {
        const expected = test.data(item);
        test.line(`if (failed || !equal(cells[${result}.data + ${position}], ${expected})) return ${index + 1};`);
        test.line('cursor = expected_start;');
      });
    } else {
      const expected = test.data(row.ожидание);
      if (fumaTests) {
        const pair = test.object({ожидание: expected, наблюдение: result}, value => value);
        const decision = test.value('fuma_assert(' + pair + ')');
        test.line('if (failed || ' + decision + '.kind != INT || (uint64_t)' + decision + '.data > 1) return 255;');
        const step = test.object({перваяОшибка: 'first_failure', номер: test.atom(index + 1), совпало: decision}, value => value);
        test.line('first_failure = fuma_test_step(' + step + ');');
        test.line('if (failed || first_failure.kind != INT || (uint64_t)first_failure.data > ' + (index + 1) + ') return 255;');
        return;
      }
      if (guestPage) test.line('if (failed || ' + result + '.kind != INT) return 2;');
      test.line('if (failed || !equal(' + result + ', ' + expected + ')) return ' + (guestPage ? 1 : index + 1) + ';');
      if (guestPage) {
        test.line('#ifdef FUMA_REPLAY_PAGE');
        // Независимая привязка и входа, и результата исключает согласованную замену пары.
        test.line('#ifdef FUMA_VZ_STREAM');
        const reference = [70, 85, 77, 49, ...row.вход, ...row.адрес, ...row.эталон[0][1]];
        test.line('static const uint8_t reference[4096] = {' + reference.join(',') + '};');
        test.line('#else');
        test.line('const volatile uint8_t *reference = (const volatile uint8_t *)0x45100000 + ' + index * 4096 + ';');
        test.line('#endif');
        test.line('for (unsigned i=0;i<4096;i++) if (page[i] != reference[i]) return 3;');
        test.line('#ifdef FUMA_REPLAY_OUTPUT');
        test.line('computed[' + index + '][0] = payload[2]; computed[' + index + '][1] = payload[3];');
        test.line('#endif');
        test.line('#endif');
      }

    }
  });
});
if (fumaTests) test.line('return (int)first_failure.data;');
if (guestPage) {
  test.line('#ifdef FUMA_CAPTURE_PAGE');
  test.line('for (unsigned n=0;n<' + cases.length + ';n++) {');
  test.line('volatile uint8_t *page = base + 4096*n;');
  test.line('for (unsigned i=0;i<7;i++) page[4+i] = pending[n][i];');
  test.line("page[0]='F'; page[1]='U'; page[2]='M'; page[3]='1';");
  test.line('}');
  test.line('#elif defined(FUMA_REPLAY_OUTPUT)');
  test.line('for (unsigned n=0;n<' + cases.length + ';n++)');
  test.line('    for (unsigned i=0;i<5;i++) output[5+5*n+i] = computed[n][i];');
  test.line('output[4] = ' + cases.length + ';');
  test.line("output[0]='F'; output[1]='U'; output[2]='R'; output[3]='1';");
  test.line('#endif');
  source.push('#ifdef FUMA_REPLAY_OUTPUT\n' +
    '#if !defined(FUMA_VZ_STREAM) || !defined(FUMA_REPLAY_PAGE) || FUMA_VZ_STREAM_PAGES != ' + (cases.length + 1) + ' || FUMA_VZ_STREAM_PAGES > 15\n' +
    '#error Invalid replay output profile\n#endif\n#define fuma_check_graph fuma_replay_output\n#endif');
}
// Режим записи выбирает граф. Загрузчик с правом записи требует отдельную точку входа.
if (saveStream || guestPage) {
  source.push('#if defined(FUMA_VZ_STREAM)' + (guestPage ? ' && defined(FUMA_CAPTURE_PAGE)' : '') +
    '\n#define fuma_check_graph fuma_check_graph_write\n#endif');
}
const capacity = guestPage ? cases.length * 4096 : cases?.[0]?.снимокСвязей === 'FUMOBS01' ? 'OBS_BYTES' : 4096;
if (siteBytes) {
  const header = JSON.stringify([siteDigest(programBytes), siteDigest(siteBytes), siteTable]) + '\n';
  source.push('static int fuma_site_run(void) {\n' + test.lines.join('\n') + '\n    return 0;\n}');
  const entry = sitePages ? 'fuma_check_graph_pages' : 'fuma_check_graph_write';
  source.push('int ' + entry + '(volatile int64_t *saved, uint32_t capacity) {\n' +
    '    return fuma_site_page((volatile uint8_t *)saved, capacity, ' + JSON.stringify(header) +
    ', ' + header.length + ', fuma_site_run);\n}');
} else
source.push('#ifdef FUMA_VZ_STREAM\nint fuma_check_graph(volatile int64_t *saved, uint32_t capacity) {\n' +
  (guestPage ? '#ifdef FUMA_REPLAY_OUTPUT\n    if (capacity != ' + (capacity + 4096) + ') return 2;\n#else\n' : '') +
  '    if (capacity != ' + capacity + ') return 2;\n' + (guestPage ? '#endif\n' : '') +
  '#else\nint fuma_check_graph(void) {\n#endif\n' + test.lines.join('\n') + '\n    return 0;\n}');
if (process.argv[4] !== '--растр-окна' || process.argv[5] !== '--символы-листа')
  process.stdout.write(source.join('\n\n') + '\n');
