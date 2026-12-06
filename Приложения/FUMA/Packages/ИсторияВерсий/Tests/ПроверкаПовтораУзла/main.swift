import Foundation
import ИсторияВерсий

let аргументы = CommandLine.arguments
let вызовы = аргументы.count == 3 && аргументы[2] == "--вызовы"
let результат = аргументы.count == 3 && аргументы[2] == "--результат"
guard аргументы.count == 2 || вызовы || результат else { exit(64) }
let каталог = URL(filePath: CommandLine.arguments[1], directoryHint: .isDirectory)
let предел = 262_144
var вход = Data()
while вход.count <= предел,
      let часть = try FileHandle.standardInput.read(upToCount: предел + 1 - вход.count), !часть.isEmpty {
    вход.append(часть)
}
guard вход.count <= предел else { exit(65) }
if результат {
    let ссылка = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: вход)
    let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
    let ответ = try история.разрешитьРезультат(ссылка)
    guard !ответ.вычислен else { exit(66) }
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode([
        "адрес": ответ.запись.описание.идентификатор, "хэш": ответ.запись.хэш,
    ]))
    exit(0)
}
if вызовы {
    let ссылки = try JSONDecoder().decode([СсылкаНаВерсиюFUMA].self, from: вход)
    guard ссылки.count == 2 else { exit(65) }
    let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
    let ответы = try ссылки.map { ссылка -> String in
        guard case .текст(let текст) = try история.повторить(ссылка).результат else {
            throw ОтказИстории.невернаяЗапись(ссылка.номер)
        }
        return текст
    }
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(ответы))
    exit(0)
}
let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
let ответ = try узел.принять(вход)
guard ответ.статус == "применено" else { exit(66) }
try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(узел.повторитьПуть()))
