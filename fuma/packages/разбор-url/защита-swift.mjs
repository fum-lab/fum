import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';

// Специализация результата графа до признака допуска. При изменении
// семантики сначала сверить автомат с полным графом поля.
const bytes = readFileSync(new URL('поле.json', import.meta.url));
if (createHash('sha256').update(bytes).digest('hex') !==
    'd33e666e87190149b1d36615343937921be5a3af2ea3c54fcb2a6f3f6b103acf')
  throw Error('Изменился профиль поля URL');
const graph = JSON.parse(bytes).шаги[0].аргументы.граф;
const vars = Object.fromEntries(graph.переменные.map(x => [x.имя, x.значение]));
const table = vars.таблица.slice(1).flatMap(x => x.slice(1));
const levels = new Map();
for (let x = vars.уровень; x !== 0; x = x[3]) levels.set(x[1][2], x[2]);
const fields = {User:'пользователь', Password:'пароль', Path:'путь', Query:'запрос', Fragment:'фрагмент'};
const body = `let classes: [UInt8] = [${table.join(',')}];
var remaining = 0;
for byte in value.utf8 {
    guard byte < 128 else { return false };
    let kind = classes[Int(byte)];
    if remaining > 0 {
        guard kind == 2 else { return false };
        remaining -= 1
    } else if kind == 5 {
        remaining = 2
    } else if kind == 0 || kind > level {
        return false
    }
};
return remaining == 0`;
console.log('    // Начало выпуска защиты URL из поле.json');
console.log(`    private static func допускаетURL(_ value: String, _ level: UInt8) -> Bool {
${body.split('\n').map(s => '        '+s).join('\n')}
    }
    private static let кодПроверкиURL = #"{ (value: String, level: UInt8) -> Bool in ${body.split('\n').map(s => s.trim()).join(' ')} }"#`);
console.log('    // Конец выпуска защиты URL');
console.log('            // Начало регистраций полей URL');
for (const [suffix, field] of Object.entries(fields)) {
  const name = 'percentEncoded'+suffix;
  const optional = suffix !== 'Path';
  const type = optional ? 'String?' : 'String';
  const level = levels.get(field);
  if (!level) throw Error(field);
  const check = optional ? 'if let value, !Self.допускаетURL(value, '+level+')' : 'if !Self.допускаетURL(value, '+level+')';
  const test = optional ? 'if let value = $1, !(\\(Self.кодПроверкиURL))(value, '+level+')' : 'if !(\\(Self.кодПроверкиURL))($1, '+level+')';
  console.log(`            if имя == "Foundation.URLComponents.${name}(URLComponents,${type}) set" {
                let задать: @Sendable (inout URLComponents, ${type}) throws -> Void = { url, value in
                    ${check} { throw NSError(domain: "FUMA.URLComponents", code: 3) }
                    url.${name} = value
                }
                let код = "{ ${test} { throw NSError(domain: \\"FUMA.URLComponents\\", code: 3) }; $0.${name} = $1 } as @Sendable (inout URLComponents, ${type}) throws -> Void"
                добавитьИзменение(имя, тип, код, задать, импорт: импорт, зависимости: зависимости, главныйАктор: false, начинаяСMacOS: начинаяСMacOS, условиеApple: условиеApple)
                эффекты[имя] = .записьКодировкиURL
                return
            }`);
};
console.log('            // Конец регистраций полей URL');
