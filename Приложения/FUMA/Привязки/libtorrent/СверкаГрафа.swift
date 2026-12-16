import Foundation
import FUMStructuringOperatorMemory

// В обоих исполнителях работает одно определение FUMA.
struct Кадр: Decodable { let следующий: Int }

do {
    let параметры = CommandLine.arguments
    guard (2...3).contains(параметры.count) else { throw CocoaError(.fileReadInvalidFileName) }
    let адрес = URL(fileURLWithPath: параметры[1])
    let граф = try ОпределениеОператора.разобрать(Data(contentsOf: адрес))
    if параметры.count == 3 && ["ввод", "холст"].contains(параметры[2]) {
        let профиль = параметры[2]
        func допуск(_ слово: UInt32, _ индекс: Int, _ всего: Int) throws -> Bool {
            let вход = "[\(слово),\(индекс),\(всего),\"\(профиль)\"]"
            let итог = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
            let перевод = try выполнитьГраф(вход)
            guard case .текст(let ответ) = итог.результат, ответ.utf8.elementsEqual(перевод.utf8),
                  ответ == "0" || ответ == "1" else { throw CocoaError(.fileReadCorruptFile) }
            return ответ == "1"
        }
        // Независимые пробы границ, подмены базы, возврата и выхода из блока.
        let запреты: [UInt32] = [
            0x39001820, 0x79000c20, 0x39000000, 0xf9000020, 0xa9000420,
            0x91000001, 0x5280001e, 0x910003ff, 0xd61f0000, 0x94000000,
            0x14000002, 0x17ffffff, 0x54000040, 0xb4000040, 0x36000040, 0
        ]
        for слово in запреты {
            if try допуск(слово, 0, 2) {
                FileHandle.standardError.write(Data("Ошибочно разрешено ARM64 \(String(слово, radix: 16))\n".utf8))
                exit(1)
            }
        }
        guard try допуск(0x39001420, 0, 2) == (профиль == "ввод"),
              try допуск(0x79000820, 0, 2) == (профиль == "ввод"),
              try допуск(0x17ffffff, 1, 2), try допуск(0xd65f03c0, 1, 2),
              try !допуск(0x52800000, 1, 2) else { throw CocoaError(.fileReadCorruptFile) }
        let код = FileHandle.standardInput.readDataToEndOfFile()
        guard !код.isEmpty, код.count % 4 == 0 else { throw CocoaError(.fileReadCorruptFile) }
        for i in 0..<(код.count / 4) {
            let слово = код.withUnsafeBytes { UInt32(littleEndian: $0.loadUnaligned(fromByteOffset: i * 4, as: UInt32.self)) }
            guard try допуск(слово, i, код.count / 4) else {
                FileHandle.standardError.write(Data("Отказ ARM64 \(параметры[2]) [\(i)] \(String(слово, radix: 16))\n".utf8))
                exit(1)
            }
        }
        FileHandle.standardOutput.write(код)
        exit(0)
    }
    if параметры.count == 3 && параметры[2] == "регистры" {
        func выпуск(_ код: String) throws -> String {
            let вход = String(decoding: try JSONEncoder().encode([код]), as: UTF8.self)
            let итог = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
            let перевод = try выполнитьГраф(вход)
            guard case .текст(let ответ) = итог.результат, ответ.utf8.elementsEqual(перевод.utf8)
            else { throw CocoaError(.fileReadCorruptFile) }
            return try JSONDecoder().decode(String.self, from: Data(перевод.utf8))
        }
        let данные = FileHandle.standardInput.readDataToEndOfFile()
        let код = String(decoding: данные, as: UTF8.self)
        let результат = try выпуск(код)
        guard !результат.isEmpty, результат.utf8.elementsEqual(данные)
        else { throw CocoaError(.fileReadCorruptFile) }
        for замена in ["str x0, [x1]", "stp x0, x1, [x2]", "bl external", ".inst 0xf9000020", "ret\n    str x0, [x1]"] {
            let проба = код.replacingOccurrences(of: "mov x0, x1", with: замена)
            guard проба != код, try выпуск(проба).isEmpty else {
                FileHandle.standardError.write(Data("Пропущена замена ARM64 — \(замена)\n".utf8))
                exit(1)
            }
        }
        FileHandle.standardOutput.write(Data(результат.utf8))
        exit(0)
    }
    var номер = 0
    while let вход = readLine() {
        номер += 1
        if параметры.count == 3 && параметры[2] == "отказ-диапазона" {
            let исходный = Result { try AutomationExecutor.выполнить(граф, вход: .текст(вход)) }
            let перевод = Result { try выполнитьГраф(вход) }
            guard case .failure(let первый as ОшибкаИсполнения) = исходный,
                  case .failure(let второй as ОшибкаИсполнения) = перевод,
                  первый.код == "диапазон-JSON", второй.код == первый.код else {
                FileHandle.standardError.write(Data("Не подтверждён общий отказ на строке \(номер)\n".utf8))
                exit(1)
            }
            print(первый.код)
            continue
        }
        let итог = try AutomationExecutor.выполнить(граф, вход: .текст(вход))
        let перевод = try выполнитьГраф(вход)
        guard case .текст(let ответ) = итог.результат, ответ.utf8.elementsEqual(перевод.utf8) else {
            FileHandle.standardError.write(Data("Расхождение исполнителей на строке \(номер)\n".utf8))
            exit(1)
        }
        if параметры.count == 3 {
            switch параметры[2] {
            case "графы":
                print(ответ)
            case "граф":
                FileHandle.standardOutput.write(Data(ответ.utf8))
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
