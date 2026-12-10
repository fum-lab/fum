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
        if let имя = аргументы.first, let команда = ОграниченныйЛистUnicode.Команда(rawValue: имя) {
            do {
                try FileHandle.standardOutput.write(contentsOf:
                    ОграниченныйЛистUnicode.выполнить(команда, аргументы: Array(аргументы.dropFirst())))
            } catch {
                FileHandle.standardError.write(Data("Ограниченный лист Unicode: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        guard let команда = аргументы.first,
              ["--проверить-команды-без-окна", "--состояние-истории", "--срез-архива-редактора", "--предъявления-истории", "--причины-предъявления",
               "--происхождение-выборки", "--повтор-архивного-указания", "--проверить-архив-предъявлений", "--проверить-архив-внимания", "--скопировать-версии-истории", "--скопировать-архив-редактора", "--проверить-повторы-версий", "--сводка-ввода"].contains(команда) else {
            ОкноТекстаFUMA.main()
            return
        }
        do {
            let вход = Array(аргументы.dropFirst())
            switch команда {
            case "--проверить-команды-без-окна":
                try вывести(СеансОкнаТекста.проверитьКомандыБезОкна(вход))
            case "--сводка-ввода":
                guard вход.count == 2, вход.allSatisfy({ $0.hasPrefix("/") })
                else { throw ОтказИстории.неверныйВход }
                let корень = URL(filePath: вход[0], directoryHint: .isDirectory)
                let каталог = URL(filePath: вход[1], directoryHint: .isDirectory)
                let определение = корень.appending(path: "fuma/packages/интервал-монотонных-часов/определение.json")
                let оператор = try ОпределениеОператора.разобрать(Data(contentsOf: определение))
                try вывести(ЖурналПредъявленияFUMA.сводкаВвода(каталог: каталог, оператор: оператор))
            case "--срез-архива-редактора":
                guard вход.count == 6, вход[0].hasPrefix("/"), let сеанс = UUID(uuidString: вход[1]),
                      let началоПоказа = Int(вход[2]), let пределПоказа = Int(вход[3]),
                      let началоВерсий = Int(вход[4]), let пределВерсий = Int(вход[5]),
                      началоПоказа >= 0, началоВерсий >= 1, (1...200).contains(пределПоказа),
                      (1...200).contains(пределВерсий) else { throw ОтказИстории.неверныйВход }
                let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
                try вывести(РедакторСИсториейFUMA.срезАрхива(каталог: каталог, сеансПоказа: сеанс,
                    предъявления: (началоПоказа, пределПоказа), версии: (началоВерсий, пределВерсий)))
            case "--состояние-истории":
                try прочитать(вход)
            case "--происхождение-выборки":
                guard [4, 5].contains(вход.count), let от = Int(вход[2]), let до = Int(вход[3]),
                      от >= 0, до >= от else { throw ОтказИстории.неверныйВход }
                let версия: Int? = вход.count == 5 ? Int(вход[4]) : nil
                guard вход.count != 5 || версия != nil else { throw ОтказИстории.неверныйВход }
                let (_, история) = try открытьИсторию(Array(вход.prefix(2)))
                try вывести(история.происхождениеВыборки(от..<до, версия: версия))
            case "--причины-предъявления":
                guard [4, 5, 6].contains(вход.count), let сеанс = UUID(uuidString: вход[2]),
                      let номер = Int(вход[3]), номер >= 0 else { throw ОтказИстории.неверныйВход }
                let (каталог, история) = try открытьИсторию(Array(вход.prefix(2)))
                let источник = try источникПрограммы(вход.dropFirst(4), каталог: каталог, сеанс: сеанс, запись: номер)
                try вывести(ЖурналПредъявленияFUMA.причины(каталог: каталог, сеанс: сеанс,
                    запись: номер, история: история, источникПрограммы: источник))
            case "--повтор-архивного-указания":
                guard [5, 6, 7].contains(вход.count), вход[0].hasPrefix("/"), let сеанс = UUID(uuidString: вход[1]),
                      let запись = Int(вход[2]), запись >= 0, let x = Int(вход[3]), let y = Int(вход[4])
                else { throw ОтказИстории.неверныйВход }
                let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
                try вывести(ЖурналПредъявленияFUMA.повторитьУказание(каталог: каталог, сеанс: сеанс,
                    запись: запись, x: x, y: y, источникПрограммы: источникПрограммы(вход.dropFirst(5), каталог: каталог, сеанс: сеанс, запись: запись)))
            case "--проверить-архив-предъявлений":
                let (каталог, история) = try открытьИсторию(вход)
                try вывести(ЖурналПредъявленияFUMA.проверитьАрхив(каталог: каталог, история: история))
            case "--скопировать-версии-истории", "--скопировать-архив-редактора":
                guard (2...3).contains(вход.count), let путьНазначения = вход.last, путьНазначения.hasPrefix("/")
                else { throw ОтказИстории.неверныйВход }
                let (архив, история) = try открытьИсторию(Array(вход.dropLast()))
                let назначение = URL(filePath: путьНазначения, directoryHint: .isDirectory)
                let источник = архив.resolvingSymlinksInPath()
                let цель = назначение.resolvingSymlinksInPath()
                let файлы = FileManager.default
                var цельВАрхиве: FileManager.URLRelationship = .other
                var архивВЦели: FileManager.URLRelationship = .other
                try файлы.getRelationship(&цельВАрхиве, ofDirectoryAt: источник, toItemAt: цель)
                try файлы.getRelationship(&архивВЦели, ofDirectoryAt: цель, toItemAt: источник)
                guard цельВАрхиве == .other, архивВЦели == .other else { throw ОтказИстории.неверныйВход }
                // Для открытия без symlink сохраняем исходный физический путь.
                let квитанция = команда == "--скопировать-архив-редактора"
                    ? try РедакторСИсториейFUMA.скопироватьАрхив(из: история, в: назначение)
                    : try история.скопироватьПодтверждённое(в: назначение)
                try вывести(квитанция)
            case "--проверить-повторы-версий":
                let (_, история) = try открытьИсторию(вход)
                try вывести(история.проверитьПовторыВерсий())
            case "--проверить-архив-внимания":
                let (_, история) = try открытьИсторию(вход)
                try вывести(РедакторСИсториейFUMA.проверитьМестноеВнимание(из: история))
            default:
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

    private static func источникПрограммы(_ аргументы: ArraySlice<String>, каталог: URL,
                                          сеанс: UUID, запись: Int) throws -> (UUID, Int)? {
        if аргументы.isEmpty { return nil }
        if аргументы.count == 1, аргументы.first == "--искать-источник" {
            return try ЖурналПредъявленияFUMA.найтиИсточникПрограммы(каталог: каталог, сеанс: сеанс, запись: запись)
                .map { ($0.сеанс, $0.запись) }
        }
        guard аргументы.count == 2, let первый = аргументы.first, let последний = аргументы.last,
              let сеанс = UUID(uuidString: первый), let запись = Int(последний), запись >= 0
        else { throw ОтказИстории.неверныйВход }
        return (сеанс, запись)
    }

    private static func открытьИсторию(_ аргументы: [String])
        throws -> (URL, ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>) {
        if аргументы.count == 1, аргументы[0].hasPrefix("/") {
            let каталог = URL(filePath: аргументы[0], directoryHint: .isDirectory)
            return (каталог, try ХранилищеВерсийFUMA(архивРедактора: каталог))
        }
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
        return (каталог, история)
    }

    private static func прочитать(_ аргументы: [String]) throws {
        let (_, история) = try открытьИсторию(аргументы)
        let снимок = история.снимок
        let след = try история.следКлавишиТекущейВерсии()
        let состояние = СостояниеИстории(версия: история.текущая, начало: снимок.начало, конец: снимок.конец,
            графем: try история.числоГрафемСнимка(), естьОтмена: история.отменаДоступна, естьПовтор: история.повторДоступен,
            неполныйХвост: история.неполныйХвост, естьСледКлавиши: след != nil, продолжения: история.продолжения.map(\.номер))
        try вывести(состояние)
    }

    private static func вывести(_ значение: some Encodable) throws {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
        try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(значение) + Data([10]))
    }
}
