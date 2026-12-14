import Foundation
import FUMStructuringOperatorMemory

// В обоих исполнителях работает одно определение FUMA.
struct Кадр: Decodable { let следующий: Int }

do {
    let параметры = CommandLine.arguments
    guard (2...3).contains(параметры.count) else { throw CocoaError(.fileReadInvalidFileName) }
    let адрес = URL(fileURLWithPath: параметры[1])
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: адрес))
    var номер = 0
    while let вход = readLine() {
        номер += 1
        let итог = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
        let перевод = try выполнитьГраф(вход)
        guard case .текст(let ответ) = итог.результат, ответ.utf8.elementsEqual(перевод.utf8) else {
            FileHandle.standardError.write(Data("Расхождение исполнителей на строке \(номер)\n".utf8))
            exit(1)
        }
        if параметры.count == 3 {
            switch параметры[2] {
            case "кадр":
                print(try JSONDecoder().decode(Кадр.self, from: Data(ответ.utf8)).следующий)
            case "пакет":
                let коды = try JSONDecoder().decode([UInt8].self, from: Data(ответ.utf8))
                print(String(decoding: try JSONEncoder().encode(коды), as: UTF8.self))
            default: throw CocoaError(.fileReadInvalidFileName)
            }
        } else {
            guard let число = Int(ответ), String(число) == ответ else { throw CocoaError(.fileReadCorruptFile) }
            print(число)
        }
    }
    guard номер > 0 else { throw CocoaError(.fileReadCorruptFile) }
} catch {
    FileHandle.standardError.write(Data("Сверка графа FUMA — \(error)\n".utf8))
    exit(1)
}
