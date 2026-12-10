import Foundation
import ИсторияВерсий

let аргументы = CommandLine.arguments
let вызовы = аргументы.count == 3 && аргументы[2] == "--вызовы"
guard аргументы.count == 2 || вызовы else { exit(64) }
let каталог = URL(filePath: CommandLine.arguments[1], directoryHint: .isDirectory)
let предел = 262_144
var вход = Data()
while вход.count <= предел,
      let часть = try FileHandle.standardInput.read(upToCount: предел + 1 - вход.count), !часть.isEmpty {
    вход.append(часть)
}
guard вход.count <= предел else { exit(65) }
if вызовы {
    let ссылки = try JSONDecoder().decode([СсылкаНаВерсиюFUMA].self, from: вход)
    guard (1...4).contains(ссылки.count) else { exit(65) }
    let история = try ИсторияВызововОператоровFUMA(открыть: каталог, толькоЧтение: true)
    let ответы = try ссылки.map { ссылка -> String in
        do {
            guard case .текст(let текст) = try история.повторить(ссылка).результат else {
                throw ОтказИстории.невернаяЗапись(ссылка.номер)
            }
            return текст
        } catch let отказ as ИсторияВызововОператоровFUMA.ОтказВызова {
            return отказ.код
        }
    }
    try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(ответы))
    exit(0)
}
let узел = try ИсторияПарногоУзлаFUMA(открыть: каталог)
let ответ = try узел.принять(вход)
guard ответ.статус == "применено" else { exit(66) }
try FileHandle.standardOutput.write(contentsOf: JSONEncoder().encode(узел.повторитьПуть()))
