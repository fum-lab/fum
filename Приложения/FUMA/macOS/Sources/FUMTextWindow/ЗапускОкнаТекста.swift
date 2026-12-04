import Foundation
import FUMStructuringOperatorMemory
import ИсторияВерсий

@main
enum ЗапускОкнаТекста {
    private struct СостояниеИстории: Encodable {
        let версия, начало, конец, графем: Int
        let естьОтмена, естьПовтор, неполныйХвост, естьСледКлавиши: Bool
        let продолжения: [Int]
    }

    @MainActor static func main() {
        let аргументы = Array(CommandLine.arguments.dropFirst())
        guard let команда = аргументы.first,
              ["--состояние-истории", "--предъявления-истории"].contains(команда) else {
            ОкноТекстаFUMA.main()
            return
        }
        do {
            let вход = Array(аргументы.dropFirst())
            if команда == "--состояние-истории" {
                try прочитать(вход)
            } else {
                guard вход.count == 2, вход[0].hasPrefix("/"), let сеанс = UUID(uuidString: вход[1]) else {
                    throw ОтказИстории.неверныйВход
                }
                let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
                try вывести(ЖурналПредъявленияFUMA.прочитать(каталог: каталог, сеанс: сеанс))
            }
        } catch {
            let строка = "История редактора FUMA: \(error)\n"
            try? FileHandle.standardError.write(contentsOf: Data(строка.utf8))
            exit(2)
        }
    }

    private static func прочитать(_ аргументы: [String]) throws {
        guard аргументы.count == 2, аргументы.allSatisfy({ $0.hasPrefix("/") }) else {
            throw ОтказИстории.неверныйВход
        }
        let корень = URL(filePath: аргументы[0], directoryHint: .isDirectory)
        let каталог = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        let определение = корень.appending(path: "fuma/packages/история-версий/переход.json")
        let программа = try ОпределениеОператора.разобрать(Data(contentsOf: определение))
        let пустойТекст = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: "", начало: 0, конец: 0))
        let история = try ХранилищеВерсийFUMA(программа: программа,
            основание: СнимокТекстовогоРедактораFUMA(пустойТекст), профиль: "текстовый-буфер.1",
            каталог: каталог, толькоЧтение: true)
        let снимок = история.снимок
        let след = try история.происхождение.map { try JSONDecoder().decode(СледКлавишиFUMA.self, from: $0) }
        let состояние = СостояниеИстории(версия: история.текущая, начало: снимок.начало, конец: снимок.конец,
            графем: снимок.текст.count, естьОтмена: история.отменаДоступна, естьПовтор: история.повторДоступен,
            неполныйХвост: история.неполныйХвост, естьСледКлавиши: след != nil, продолжения: история.продолжения.map(\.номер))
        try вывести(состояние)
    }

    private static func вывести(_ значение: some Encodable) throws {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(значение) + Data([10]))
    }
}
