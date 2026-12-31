import AppKit
import CryptoKit
import Foundation
import FUMPureModelStep
import FUMStructuringOperatorMemory
import ИсторияВерсий
import КонтейнерНаблюдений
import ПутиИсполнения

@main
enum ЗапускОкнаТекста {
    static let предупреждение = "⚠ Хост macOS / Unix. Приоритет — FUMOS"


    private struct СостояниеИстории: Encodable {
        let версия, начало, конец, графем: Int
        let естьОтмена, естьПовтор, неполныйХвост, естьСледКлавиши: Bool
        let продолжения: [Int]
    }

    @MainActor static func main() async {
        let аргументы = Array(CommandLine.arguments.dropFirst())
        FileHandle.standardError.write(Data(("FUMA:PLATFORM:HOST " + предупреждение
            + ". Этот запуск не подтверждает исполнение в госте.\n").utf8))
        if let режим = аргументы.first, ["--пример-журнала", "--экспорт-журнала", "--продолжить-журнал"].contains(режим) {
            do {
                let вход = Array(аргументы.dropFirst())
                if режим == "--экспорт-журнала" {
                    try FileHandle.standardOutput.write(contentsOf: ПримерЖурнала.экспорт(вход))
                    return
                }
                if режим == "--продолжить-журнал" {
                    guard вход.count == 4 else { throw ОшибкаВходаЖурнала() }
                    var граф = Data()
                    while let блок = try FileHandle.standardInput.read(upToCount: 65537 - граф.count), !блок.isEmpty {
                        граф.append(блок)
                        guard граф.count <= 65536 else { throw CocoaError(.fileReadTooLarge) }
                    }
                    print(try ПримерЖурнала.продолжить(граф, вход))
                    return
                }
                let результат = try ПримерЖурнала.встроенный(вход)
                print(String(decoding: try JSONEncoder().encode(результат), as: UTF8.self))
            } catch {
                let код = (error as? ОтказЖурнала)?.rawValue ?? (error is ОшибкаВходаЖурнала ? "journal-input" : "journal-error")
                FileHandle.standardError.write(Data("FUMA journal example failed [\(код)]\n".utf8))
                exit(2)
            }
            return
        }
        if let команда = аргументы.first, команда == "--разобрать-url" || команда == "--разобрать-url-байты" {
            do {
                let читаетПоток = команда == "--разобрать-url-байты"
                guard аргументы.count == (читаетПоток ? 1 : 2),
                      let ресурс = Bundle.main.url(forResource: "адрес", withExtension: "json",
                          subdirectory: "fuma/packages/разбор-url") else { throw ОтказИстории.неверныйВход }
                let граф = try ОпределениеОператора.разобрать(Data(contentsOf: ресурс))
                let байты = читаетПоток
                    ? try КонечныйВвод.прочитать(.standardInput, предел: ПределыИсполнения().байтовВхода)
                    : Data(аргументы[1].utf8)
                let вход = try JSONEncoder().encode(["байты": Array(байты)])
                let итог = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: вход, as: UTF8.self)))
                guard case .текст(let ответ) = итог.результат else { throw ОтказИстории.неверныйВход }
                print(ответ)
            } catch {
                FileHandle.standardError.write(Data("Разбор URL FUMA: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--скопировать-историю-fumos-unix" {
            do {
                guard аргументы.count == 3, аргументы.dropFirst().allSatisfy({ $0.hasPrefix("/") })
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                try ОкноВводаFUMOS.скопироватьИсторию(
                    из: URL(filePath: аргументы[1], directoryHint: .isDirectory),
                    в: URL(filePath: аргументы[2], directoryHint: .isDirectory))
            } catch {
                FileHandle.standardError.write(Data("Копирование истории FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--импортировать-ресурс-холста-fumos-unix" {
            do {
                guard аргументы.count == 4, аргументы[1].hasPrefix("/"), аргументы[2] == "--история",
                      аргументы[3].hasPrefix("/")
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                let адрес = try ЖурналВводаFUMOS.импортироватьРесурсХолста(URL(filePath: аргументы[1]),
                    каталог: URL(filePath: аргументы[3], directoryHint: .isDirectory))
                print(адрес)
            } catch {
                FileHandle.standardError.write(Data("Импорт ресурса холста FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--наблюдать-запрос-fumos-unix" {
            do {
                guard аргументы.count == 3, аргументы[1] == "--история", аргументы[2].hasPrefix("/")
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                try await ЖурналВводаFUMOS.наблюдатьЗапрос(
                    каталог: URL(filePath: аргументы[2], directoryHint: .isDirectory))
            } catch {
                FileHandle.standardError.write(Data("Наблюдение запроса FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--принять-диск-fumos-unix" {
            do {
                guard аргументы.count == 4, аргументы[1].hasPrefix("/"), аргументы[2] == "--история",
                      аргументы[3].hasPrefix("/"),
                      let исполнитель = Bundle.main.url(forAuxiliaryExecutable: "fum-replay-input")
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                let итог = try await ОкноВводаFUMOS.принятьДискAppleVM(URL(filePath: аргументы[1]),
                    каталог: URL(filePath: аргументы[3], directoryHint: .isDirectory), исполнитель: исполнитель)
                print("FUMA:UNIX:INPUT:IMPORT:OK \(итог)")
            } catch {
                FileHandle.standardError.write(Data("Импорт диска FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        let полныйСнимок = аргументы.first == "--экспорт-снимка-fumos-unix"
        let экспорт = полныйСнимок || аргументы.first == "--экспорт-диска-fumos-unix"
        if аргументы.first == "--сверить-историю-fumos-unix" || экспорт {
            do {
                let сКвитанцией = !экспорт && аргументы.last == "--квитанция"
                let аргументы = сКвитанцией ? Array(аргументы.dropLast()) : аргументы
                guard (аргументы.count == 3 || (!экспорт && аргументы.count == 6)),
                      аргументы[1] == "--история", аргументы[2].hasPrefix("/"),
                      let исполнитель = Bundle.main.url(forAuxiliaryExecutable: "fum-replay-input")
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                let диапазон: ClosedRange<Int>?
                if аргументы.count == 6 {
                    guard аргументы[3] == "--записи", let первая = Int(аргументы[4]), let последняя = Int(аргументы[5]),
                          первая > 0, первая <= последняя else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    диапазон = первая...последняя
                } else {
                    диапазон = nil
                }
                let каталог = URL(filePath: аргументы[2], directoryHint: .isDirectory)
                let итог = try await ОкноВводаFUMOS.сверитьИсторию(
                    каталог: каталог, исполнитель: исполнитель, диапазон: диапазон, сКвитанцией: сКвитанцией)
                if полныйСнимок {
                    _ = try ОкноВводаFUMOS.прочитатьСнимок(итог.снимок)
                    try FileHandle.standardOutput.write(contentsOf: итог.снимок)
                } else if экспорт {
                    guard итог.снимок.count == 512, итог.снимок[470] != 2 else { throw ПотокВводаFUMOS.Отказ.недоступен }
                    var диск = Data(repeating: 0, count: 512)
                    диск.append(итог.снимок)
                    диск.append(Data(repeating: 0, count: 3072))
                    try FileHandle.standardOutput.write(contentsOf: диск)
                } else if let квитанция = итог.квитанция {
                    try вывести(квитанция)
                } else if let диапазон {
                    print("FUMA:UNIX:INPUT:HISTORY:OK \(диапазон.lowerBound) \(диапазон.upperBound)")
                } else {
                    print("FUMA:UNIX:INPUT:HISTORY:OK \(итог.записей)")
                }
            } catch let отказ as ОкноВводаFUMOS.НесовпадениеИстории {
                FileHandle.standardError.write(Data("История FUMOS: запись \(отказ.номер), \(отказ.причина)\n".utf8))
                exit(2)
            } catch {
                FileHandle.standardError.write(Data("История FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        let основнойUnix = Bundle.main.object(forInfoDictionaryKey: "FUMADefaultEditorRuntime") as? String == "unix"
        if аргументы.first == "--редактор-macos" {
            ОкноТекстаFUMA.main(вход: Array(CommandLine.arguments.prefix(1)) + аргументы.dropFirst())
            return
        }
        let штатныйЗапускUnix = аргументы.isEmpty && основнойUnix
        let потокРезультатов = аргументы.count == 4 && аргументы[0] == "--окно-fumos-unix"
            && аргументы[3] == "--поток-результатов"
        let оконныйРисунок = аргументы.first == "--проверить-рисунок-codex-в-окне"
        let оконнаяПрокрутка = аргументы.first == "--проверить-прокрутку-в-окне-fumos-unix"
        let командыОкнаFUMOS = ["--повторить-показ-fumos-unix", "--подготовить-историю-рисунка-codex", "--проверить-историю-рисунка-codex", "--проверить-прокрутку-в-окне-fumos-unix", "--проверить-рисунок-codex-в-окне", "--проверить-повтор-графем-fumos-unix", "--проверить-рисунок-codex", "--проверить-рисунок-агента-fumos-unix", "--окно-fumos-unix", "--проверить-окно-fumos-unix", "--проверить-восстановление-fumos-unix", "--проверить-показ-серии-fumos-unix", "--проверить-серию-ввода-fumos-unix", "--проверить-leap-fumos-unix", "--проверить-предел-полосы-fumos-unix", "--проверить-предъявление-fumos-unix", "--проверить-результат-fumos-unix",
            "--проверить-восстановление-холста-fumos-unix", "--проверить-восстановление-изображения-fumos-unix",
            "--проверить-восстановление-видео-fumos-unix", "--проверить-восстановление-аудио-fumos-unix",
            "--проверить-восстановление-модели-fumos-unix", "--проверить-агента-fumos-unix", "--проверить-замену-запроса-codex",
            "--проверить-восстановление-агента-fumos-unix", "--проверить-изменение-fuma", "--проверить-повтор-изменения-fuma"]
        let команда = штатныйЗапускUnix ? "--окно-fumos-unix" : аргументы.first
        let подготовкаРисунка = команда == "--подготовить-историю-рисунка-codex"
        let историяРисунка = подготовкаРисунка || команда == "--проверить-историю-рисунка-codex"
        let пробаЗаменыЗапроса = команда == "--проверить-замену-запроса-codex"
        let пробаМодели = команда == "--проверить-агента-fumos-unix"
        let пробаИзменения = команда == "--проверить-изменение-fuma"
        let пробаПовтораИзменения = команда == "--проверить-повтор-изменения-fuma"
        let пробаПовтораМодели = команда == "--проверить-восстановление-агента-fumos-unix"
        if let команда, командыОкнаFUMOS.contains(команда) {
            do {
                let повторПоказа = команда == "--повторить-показ-fumos-unix"
                guard !повторПоказа || аргументы.count == 4 else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                guard штатныйЗапускUnix || (аргументы.count == 1 && команда != "--проверить-результат-fumos-unix") ||
                    ((аргументы.count == 3 || потокРезультатов || повторПоказа) && аргументы[1] == "--история" &&
                        аргументы[2].hasPrefix("/")),
                      let исполнитель = Bundle.main.url(forAuxiliaryExecutable: "fum-replay-input")
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                let каталог: URL?
                if штатныйЗапускUnix {
                    guard let идентификатор = Bundle.main.bundleIdentifier,
                          !идентификатор.isEmpty, !идентификатор.contains("/")
                    else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    let файлы = FileManager.default
                    let поддержка = try файлы.url(for: .applicationSupportDirectory, in: .userDomainMask,
                        appropriateFor: nil, create: true)
                    let история = поддержка.appending(path: идентификатор + "/История-FUMOS-Unix", directoryHint: .isDirectory)
                    try файлы.createDirectory(at: история, withIntermediateDirectories: true,
                        attributes: [.posixPermissions: 0o700])
                    каталог = история
                } else {
                    каталог = аргументы.count >= 3 ? URL(filePath: аргументы[2], directoryHint: .isDirectory) : nil
                }
                let окно = try ОкноВводаFUMOS(исполнитель: исполнитель, каталог: каталог)
                if повторПоказа {
                    try await окно.восстановить()
                    try await окно.восстановитьХолст(повтор: аргументы[3])
                    print("FUMA:UNIX:CANVAS:REPLAY", окно.состояниеПоказа)
                    return
                }
                func подготовитьОкно() async throws {
                    try await окно.восстановить()
                    try await окно.восстановитьХолст()
                    if окно.неполныйПоказ { return }
                    let имяВерсии = Bundle.main.object(forInfoDictionaryKey: "FUMACodexVersion") as? String ?? "0.174.0"
                    if историяРисунка || штатныйЗапускUnix || оконныйРисунок || команда == "--проверить-рисунок-codex" || пробаМодели || пробаПовтораМодели || пробаЗаменыЗапроса,
                       let cli = Bundle.main.object(forInfoDictionaryKey: "FUMACodexExecutable") as? String,
                       cli.hasPrefix("/"),
                       let профиль = Bundle.main.url(forResource: "Профиль-Codex", withExtension: "json") {
                        guard let версия = CodexCLIContinuation.Version(rawValue: имяВерсии)
                        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                        let модель = CodexCLIContinuation(executable: URL(filePath: cli),
                            catalog: try Data(contentsOf: профиль), version: версия)
                        try окно.подключитьМодель(модель)
                    }
                    if штатныйЗапускUnix || пробаИзменения,
                       let cli = Bundle.main.object(forInfoDictionaryKey: "FUMACodexExecutable") as? String,
                       let дерево = Bundle.main.object(forInfoDictionaryKey: "FUMAChangeWorktree") as? String,
                       cli.hasPrefix("/"), дерево.hasPrefix("/") {
                        guard let версия = CodexCLIContinuation.Version(rawValue: имяВерсии)
                        else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                        окно.подключитьИзменениеFUMA(ИзменениеFUMA(
                            codex: URL(filePath: cli), дерево: URL(filePath: дерево, directoryHint: .isDirectory),
                            версия: версия))
                    }
                }
                if оконнаяПрокрутка || оконныйРисунок || команда == "--окно-fumos-unix" || команда == "--проверить-предъявление-fumos-unix" || команда == "--проверить-показ-серии-fumos-unix" {
                    // После await восстановление продолжается на главной очереди.
                    // Вложенный run() там задержал бы все следующие задачи ввода.
                    let приложение = NSApplication.shared
                    приложение.setActivationPolicy(.regular)
                    Task { @MainActor in
                        do {
                            try await подготовитьОкно()
                            приложение.delegate = окно
                            окно.добавитьМенюИзменения(приложение)
                            окно.showWindow(nil)
                            приложение.activate(ignoringOtherApps: true)
                            if окно.неполныйПоказ { return }
                            if оконнаяПрокрутка {
                                guard каталог != nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                                try await окно.проверитьПределПолосы(предъявление: true)
                                FileHandle.standardOutput.write(Data("FUMA:UNIX:INPUT:SCROLL:PRESENT:OK\n".utf8))
                                окно.window?.performClose(nil)
                            } else if оконныйРисунок {
                                guard каталог != nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                                try await окно.проверитьРисунокАгента(живой: true, предъявление: true)
                                FileHandle.standardOutput.write(Data("FUMA:UNIX:CANVAS:DRAW:PRESENT:OK\n".utf8))
                                окно.window?.performClose(nil)
                            } else if команда == "--проверить-показ-серии-fumos-unix" {
                                try await окно.проверитьСериюВвода(предъявление: true)
                                FileHandle.standardOutput.write(Data("FUMA:UNIX:INPUT:192:PRESENT:OK\n".utf8))
                                окно.window?.performClose(nil)
                            } else if команда == "--проверить-предъявление-fumos-unix" {
                                try await окно.проверить(предъявление: true)
                            } else if потокРезультатов {
                                do {
                                    try await окно.обслужитьРезультатыХолста()
                                } catch {
                                    FileHandle.standardError.write(Data("Поток результатов FUMOS: \(error)\n".utf8))
                                }
                            }
                        } catch {
                            FileHandle.standardError.write(Data("Окно FUMOS: \(error)\n".utf8))
                            exit(2)
                        }
                    }
                    withExtendedLifetime(окно) { приложение.run() }
                    return
                }
                try await подготовитьОкно()
                if окно.неполныйПоказ {
                    print("FUMA:UNIX:CANVAS:PREFIX", окно.состояниеПоказа)
                    exit(3)
                }
                if историяРисунка {
                    guard каталог != nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    try await окно.проверитьИсториюРисунка(подготовка: подготовкаРисунка)
                    print("FUMA:UNIX:CANVAS:HISTORY:OK")
                } else if команда == "--проверить-рисунок-агента-fumos-unix" || команда == "--проверить-рисунок-codex" {
                    guard каталог != nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    if команда == "--проверить-рисунок-агента-fumos-unix" { try ЖурналВводаFUMOS.проверитьНеизменяемость() }
                    try await окно.проверитьРисунокАгента(живой: команда == "--проверить-рисунок-codex")
                    print("FUMA:UNIX:CANVAS:DRAW:OK")
                } else if пробаИзменения || пробаПовтораИзменения {
                    guard каталог != nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    try await окно.проверитьИзменениеFUMA(восстановление: пробаПовтораИзменения)
                    print("FUMA:UNIX:CANVAS:CHANGE:OK")
                } else if пробаЗаменыЗапроса {
                    guard let каталог else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    try await окно.проверитьЗаменуЗапроса(каталог: каталог)
                    print("FUMA:UNIX:CANVAS:CODEX:SUPERSEDE:OK")
                } else if пробаМодели || пробаПовтораМодели {
                    guard каталог != nil else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                    try await окно.проверитьМодельныйСеанс(восстановление: пробаПовтораМодели)
                    print("FUMA:UNIX:CANVAS:CODEX:OK")
                } else if команда == "--проверить-восстановление-модели-fumos-unix" {
                    try окно.проверитьМодельХолста()
                    print("FUMA:UNIX:CANVAS:OBJ:RESTORE:OK")
                } else if команда == "--проверить-восстановление-аудио-fumos-unix" {
                    try await окно.проверитьАудиоХолста()
                    print("FUMA:UNIX:CANVAS:FLAC:RESTORE:OK")
                } else if команда == "--проверить-восстановление-видео-fumos-unix" {
                    try await окно.проверитьВидеоклипХолста()
                    print("FUMA:UNIX:CANVAS:VIDEO:RESTORE:OK")
                } else if команда == "--проверить-восстановление-изображения-fumos-unix" {
                    try окно.проверитьИзображениеХолста()
                    print("FUMA:UNIX:CANVAS:PNG:RESTORE:OK")
                } else if команда == "--проверить-восстановление-холста-fumos-unix" {
                    try окно.проверитьЦелевойТекст()
                    print("FUMA:UNIX:CANVAS:RESTORE:OK")
                } else if команда == "--проверить-окно-fumos-unix" {
                    try await окно.проверить()
                    print("FUMA:UNIX:INPUT:WINDOW:OK")
                } else if команда == "--проверить-результат-fumos-unix" {
                    try await окно.проверить()
                    try await окно.обслужитьРезультатыХолста()
                    try окно.проверитьЦелевойТекст()
                } else if команда == "--проверить-повтор-графем-fumos-unix" {
                    try await окно.проверитьПовторГрафем()
                } else if команда == "--проверить-серию-ввода-fumos-unix" {
                    try await окно.проверитьСериюВвода()
                    print("FUMA:UNIX:INPUT:192:OK")
                } else if команда == "--проверить-leap-fumos-unix" {
                    try await окно.проверитьLEAP()
                    print("FUMA:UNIX:LEAP:OK")
                } else if команда == "--проверить-предел-полосы-fumos-unix" {
                    try await окно.проверитьПределПолосы()
                } else if команда == "--проверить-восстановление-fumos-unix" {
                    try окно.проверитьВосстановление()
                    print("FUMA:UNIX:INPUT:RESTORE:OK")
                }
            } catch {
                FileHandle.standardError.write(Data("Окно FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--проверить-поток-ввода-fumos" {
            do {
                guard аргументы.count == 4, аргументы.dropFirst().allSatisfy({ $0.hasPrefix("/") }),
                      let исполнитель = Bundle.main.url(forAuxiliaryExecutable: "fum-replay-input")
                else { throw ПотокВводаFUMOS.Отказ.неверныйЗапрос }
                let диски = try аргументы.dropFirst().map { try Data(contentsOf: URL(filePath: $0)) }
                let сеанс = try ПотокВводаFUMOS(исполнитель: исполнитель)
                guard try await сеанс.повторить(диски[0]) == диски[2],
                      try await сеанс.повторить(диски[1]) == nil,
                      try await сеанс.повторить(диски[0]) == диски[2]
                else { throw ПотокВводаFUMOS.Отказ.неверныйОтвет }
                await сеанс.закрыть()
                print("FUMA:UNIX:INPUT:CLIENT:OK")
            } catch {
                FileHandle.standardError.write(Data("Поток ввода FUMOS: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--повторить-ввод-fumos" {
            let поток = аргументы == ["--повторить-ввод-fumos", "--поток"]
            guard аргументы.count == 1 || поток,
                  let ресурс = Bundle.main.url(forAuxiliaryExecutable: "fum-replay-input")
            else {
                FileHandle.standardError.write(Data("Повтор FUMOS требует пакета FUMA.app для ARM64 и диска в stdin.\n".utf8))
                exit(2)
            }
            do {
                let процесс = Process()
                процесс.executableURL = ресурс
                процесс.arguments = поток ? ["--stream"] : []
                процесс.standardInput = FileHandle.standardInput
                процесс.standardOutput = FileHandle.standardOutput
                процесс.standardError = FileHandle.standardError
                try процесс.run()
                процесс.waitUntilExit()
                exit(процесс.terminationReason == .exit ? процесс.terminationStatus : 128 + процесс.terminationStatus)
            } catch {
                FileHandle.standardError.write(Data("Повтор FUMOS: \(error)\n".utf8))
                exit(2)
            }
        }
        if аргументы.first == "--проверить-историю-нативного-перехода" {
            do {
                guard (аргументы.count == 2 || (аргументы.count == 3 && аргументы[2] == "--несовместимый")),
                      аргументы[1].hasPrefix("/")
                else { throw НативныйПереходТекста.Отказ.проба }
                try вывести(СеансОкнаТекста.проверитьИсториюМодуля(
                    URL(filePath: аргументы[1], directoryHint: .isDirectory), несовместимый: аргументы.count == 3))
            } catch {
                FileHandle.standardError.write(Data("История нативного перехода: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы == ["--проверить-нативный-переход"] {
            do {
                try вывести(проверитьНативныйПереход())
            } catch {
                FileHandle.standardError.write(Data("Нативный переход текста: \(error)\n".utf8))
                exit(2)
            }
            return
        }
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
        if аргументы.first == "--открыть-снимок-областей-внимания" {
            do {
                guard аргументы.count == 2 else { throw СнимокОбластейВнимания.Ошибка.неверныйАдрес }
                try ОкноАрхиваОбластейВнимания.открыть(аргументы[1])
            } catch {
                FileHandle.standardError.write(Data("Снимок областей внимания: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        if аргументы.first == "--проверить-снимок-областей-внимания" {
            do {
                guard аргументы.count == 2 else { throw СнимокОбластейВнимания.Ошибка.неверныйАдрес }
                let каталог = try ПутиПриложения.внешнийФизическийКаталог(аргументы[1])
                guard let событие = UUID(uuidString: каталог.lastPathComponent)
                else { throw СнимокОбластейВнимания.Ошибка.неверныйАдрес }
                let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
                let снимок = try СнимокОбластейВнимания.повторить(событие, из: сегмент)
                try вывести(снимок.квитанцияПовтора(из: сегмент))
            } catch {
                FileHandle.standardError.write(Data("Снимок областей внимания: \(error)\n".utf8))
                exit(2)
            }
            return
        }
        guard let команда = аргументы.first,
              команда == "--подготовить-страницы-редактора" || команда == "--проверить-запись-страниц-без-окна" ||
              команда == "--сохранить-кэш-страниц-редактора" ||
              ["--проверить-команды-без-окна", "--проверить-отложенный-ввод-без-окна", "--измерить-отложенный-ввод-без-окна", "--состояние-истории", "--срез-архива-редактора", "--сводная-лента-архива-редактора", "--лента-архива-редактора", "--повтор-ввода-версии", "--повтор-записи-ввода", "--предъявления-истории", "--эпизод-предъявления", "--повтор-разбиения", "--причины-предъявления",
               "--происхождение-выборки", "--повтор-архивного-указания", "--проверить-архив-предъявлений", "--проверить-архив-внимания", "--скопировать-версии-истории", "--скопировать-архив-редактора", "--скопировать-составной-архив-редактора", "--проверить-повторы-версий", "--сводка-ввода", "--темп-текстовой-ветви", "--повторить-квитанцию-темпа"].contains(команда) else {
            ОкноТекстаFUMA.main()
            return
        }
        do {
            let вход = Array(аргументы.dropFirst())
            switch команда {
            case "--подготовить-страницы-редактора":
                let (каталог, история) = try открытьИсторию(вход)
                try вывести(история.подготовитьСтраницыРедактора(в: каталог))
            case "--сохранить-кэш-страниц-редактора":
                let (каталог, история) = try открытьИсторию(вход)
                try история.подключитьПодготовленныеСтраницыРедактора(в: каталог)
                guard let версия = история.ссылкаНаВерсию else { throw ОтказИстории.неверныйВход }
                try вывести(["версия": версия.номер, "сохранено-страниц": история.сохранитьКэшСтраницЗаписи(версия)])
            case "--измерить-отложенный-ввод-без-окна":
                try вывести(СеансОкнаТекста.измеритьОтложенныйВводБезОкна(вход))
            case "--проверить-отложенный-ввод-без-окна":
                try вывести(СеансОкнаТекста.проверитьОтложенныйВводБезОкна(вход))
            case "--проверить-команды-без-окна":
                try вывести(СеансОкнаТекста.проверитьКомандыБезОкна(вход))
            case "--проверить-запись-страниц-без-окна":
                try вывести(СеансОкнаТекста.проверитьКомандыБезОкна(вход, сЗаписьюСтраниц: true))
            case "--сводка-ввода":
                guard вход.count == 2, вход.allSatisfy({ $0.hasPrefix("/") })
                else { throw ОтказИстории.неверныйВход }
                let корень = URL(filePath: вход[0], directoryHint: .isDirectory)
                let каталог = URL(filePath: вход[1], directoryHint: .isDirectory)
                let определение = корень.appending(path: "fuma/packages/интервал-монотонных-часов/определение.json")
                let оператор = try ОпределениеОператора.разобрать(Data(contentsOf: определение))
                try вывести(ЖурналПредъявленияFUMA.сводкаВвода(каталог: каталог, оператор: оператор))
            case "--темп-текстовой-ветви":
                try вывестиТемпВетви(вход)
            case "--повторить-квитанцию-темпа":
                try повторитьКвитанциюТемпа(вход)
            case "--сводная-лента-архива-редактора":
                guard (4...5).contains(вход.count), вход[0].hasPrefix("/"), let начало = Int(вход[1]), начало >= 1,
                      let предел = Int(вход[2]), (1...200).contains(предел) else { throw ОтказИстории.неверныйВход }
                let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
                if вход.count == 5 {
                    guard вход[3] == "--все-сеансы", let пределПоказа = Int(вход[4]), (1...200).contains(пределПоказа)
                    else { throw ОтказИстории.неверныйВход }
                    try вывести(РедакторСИсториейFUMA.своднаяЛентаАрхива(
                        каталог: каталог, версии: (начало, предел), пределПоказа: пределПоказа))
                } else {
                    let сеансы = try JSONDecoder().decode([СводнаяЛентаАрхиваFUMA.ЗапросСеанса].self, from: Data(вход[3].utf8))
                    guard сеансы.allSatisfy({ $0.начало >= 0 && (1...200).contains($0.предел) })
                    else { throw ОтказИстории.неверныйВход }
                    try вывести(РедакторСИсториейFUMA.своднаяЛентаАрхива(
                        каталог: каталог, версии: (начало, предел), сеансы: сеансы))
                }
            case "--срез-архива-редактора", "--лента-архива-редактора":
                guard вход.count >= 6, (вход.count == 6 || команда == "--лента-архива-редактора"),
                      вход.dropFirst(6).allSatisfy({ $0.hasPrefix("/") }), вход[0].hasPrefix("/"), let сеанс = UUID(uuidString: вход[1]),
                      let началоПоказа = Int(вход[2]), let пределПоказа = Int(вход[3]),
                      let началоВерсий = Int(вход[4]), let пределВерсий = Int(вход[5]),
                      началоПоказа >= 0, началоВерсий >= 1, (1...200).contains(пределПоказа),
                      (1...200).contains(пределВерсий) else { throw ОтказИстории.неверныйВход }
                let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
                if команда == "--лента-архива-редактора" {
                    try вывести(РедакторСИсториейFUMA.лентаАрхива(каталог: каталог, сеансПоказа: сеанс,
                        предъявления: (началоПоказа, пределПоказа), версии: (началоВерсий, пределВерсий),
                        продолжения: вход.dropFirst(6).map { URL(filePath: $0, directoryHint: .isDirectory) }))
                } else {
                    try вывести(РедакторСИсториейFUMA.срезАрхива(каталог: каталог, сеансПоказа: сеанс,
                    предъявления: (началоПоказа, пределПоказа), версии: (началоВерсий, пределВерсий)))
                }
            case "--повтор-записи-ввода":
                guard вход.count == 2, let номер = Int(вход[1]), номер >= 1
                else { throw ОтказИстории.неверныйВход }
                let (_, история) = try открытьИсторию([вход[0]])
                try вывести(история.повторитьВвод(сЗаписи: номер))
            case "--повтор-ввода-версии":
                guard вход.count == 2, вход[1].utf8.count <= 256
                else { throw ОтказИстории.неверныйВход }
                let версия = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: Data(вход[1].utf8))
                let (_, история) = try открытьИсторию([вход[0]])
                try вывести(история.повторитьВвод(версии: версия))
            case "--состояние-истории":
                try прочитать(вход)
            case "--происхождение-выборки":
                guard [4, 5].contains(вход.count), let от = Int(вход[2]), let до = Int(вход[3]),
                      от >= 0, до >= от else { throw ОтказИстории.неверныйВход }
                let версия: Int? = вход.count == 5 ? Int(вход[4]) : nil
                guard вход.count != 5 || версия != nil else { throw ОтказИстории.неверныйВход }
                let (_, история) = try открытьИсторию(Array(вход.prefix(2)))
                try вывести(история.происхождениеВыборки(от..<до, версия: версия))
            case "--повтор-разбиения":
                guard вход.count == 3, вход[0].hasPrefix("/"), let сеанс = UUID(uuidString: вход[1]),
                      let запись = Int(вход[2]), запись >= 0 else { throw ОтказИстории.неверныйВход }
                let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
                try вывести(ЖурналПредъявленияFUMA.повторитьРазбиение(каталог: каталог, сеанс: сеанс, запись: запись))
            case "--эпизод-предъявления":
                guard вход.count == 3, let сеанс = UUID(uuidString: вход[1]),
                      let запись = Int(вход[2]), запись >= 0 else { throw ОтказИстории.неверныйВход }
                let (_, история) = try открытьИсторию([вход[0]])
                try вывести(ЖурналПредъявленияFUMA.эпизод(сеанс: сеанс, доЗаписи: запись, история: история))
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
            case "--скопировать-составной-архив-редактора":
                guard вход.count >= 3, вход.allSatisfy({ $0.hasPrefix("/") })
                else { throw ОтказИстории.неверныйВход }
                let цель = URL(filePath: вход[0], directoryHint: .isDirectory)
                let начало = URL(filePath: вход[1], directoryHint: .isDirectory)
                let продолжения = вход.dropFirst(2).map { URL(filePath: $0, directoryHint: .isDirectory) }
                let история = try ХранилищеВерсийFUMA(архивРедактора: начало, продолжения: продолжения)
                try вывести(РедакторСИсториейFUMA.скопироватьСоставнойАрхив(из: история, в: цель))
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

    private struct НаблюдениеНативногоПерехода: Encodable {
        let pid: Int32
        let версии: [String]
        let отказЗаписиСохранилВерсию: Bool
    }

    private enum КонтрольныйОтказНативногоПерехода: Error { case запись }

    private static func проверитьНативныйПереход() throws -> НаблюдениеНативногоПерехода {
        guard let ресурсы = Bundle.main.resourceURL else { throw НативныйПереходТекста.Отказ.квитанция }
        let путь = ресурсы.appending(path: "fuma/packages/текстовый-буфер/переход.json")
        let данные = try НативныйОбразABI1.прочитать(путь, предел: 65_536)
        guard let модуль = try НативныйПереходТекста.изРесурсовПриложения(граф: данные),
              let вторая = модуль.версии.first(where: { $0 != модуль.начальная })
        else { throw НативныйПереходТекста.Отказ.квитанция }
        let пробы = try модуль.пробы(граф: ОпределениеОператора.разобрать(данные))
        var переключения: [String] = []
        func сверитьПробы(версия: String) throws {
            guard модуль.активнаяВерсия == версия else { throw НативныйПереходТекста.Отказ.проба }
            for (вход, ожидание) in пробы {
                guard case .снимок(let байты) = try модуль.исполнить(вход), байты == ожидание
                else { throw НативныйПереходТекста.Отказ.проба }
            }
        }
        try модуль.активировать(модуль.начальная, пробы: пробы) { переключения.append(модуль.начальная) }
        try сверитьПробы(версия: модуль.начальная)
        do {
            try модуль.активировать(вторая, пробы: пробы) { throw КонтрольныйОтказНативногоПерехода.запись }
            throw НативныйПереходТекста.Отказ.проба
        } catch КонтрольныйОтказНативногоПерехода.запись {
            try сверитьПробы(версия: модуль.начальная)
        }
        for версия in [вторая, модуль.начальная] {
            try модуль.активировать(версия, пробы: пробы) { переключения.append(версия) }
            try сверитьПробы(версия: версия)
        }
        return .init(pid: ProcessInfo.processInfo.processIdentifier, версии: переключения,
            отказЗаписиСохранилВерсию: true)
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
        if try !ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>.продолженияКопии(в: каталог).isEmpty {
            return (каталог, try ХранилищеВерсийFUMA(архивРедактора: каталог))
        }
        let определение = корень.appending(path: "fuma/packages/история-версий/переход.json")
        let программа = try ОпределениеОператора.разобрать(Data(contentsOf: определение))
        let пустойТекст = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: "", начало: 0, конец: 0))
        let история = try ХранилищеВерсийFUMA(программа: программа,
            основание: СнимокТекстовогоРедактораFUMA(пустойТекст), профиль: "текстовый-буфер.1",
            каталог: каталог, толькоЧтение: true)
        return (каталог, история)
    }

    private struct ОпределениеТемпа: Codable {
        let байты: Data
        let sha256: String

        init(_ байты: Data) {
            self.байты = байты
            sha256 = Self.отпечаток(байты)
        }

        func разобрать() throws -> ОпределениеОператора {
            guard sha256 == Self.отпечаток(байты) else { throw ОтказИстории.неверныйВход }
            return try ОпределениеОператора.разобрать(байты)
        }

        private static func отпечаток(_ данные: Data) -> String {
            SHA256.hash(data: данные).map { String(format: "%02x", $0) }.joined()
        }
    }

    private struct КвитанцияТемпа: Codable {
        let схема: Int
        let вершина: СсылкаНаВерсиюFUMA
        let порогПаузыНс: Int64
        let интервал, сводка: ОпределениеТемпа
        let результат: String
    }

    private static func вывестиТемпВетви(_ аргументы: [String]) throws {
        let нужнаКвитанция = аргументы.first == "--квитанция"
        let пути = нужнаКвитанция ? Array(аргументы.dropFirst()) : аргументы
        let отдельныеОпределения = пути.first == "--определения"
        let вход = отдельныеОпределения ? Array(пути.dropFirst()) : пути
        guard вход.count == 4, вход[0].hasPrefix("/"), вход[1].hasPrefix("/"),
              вход[2].utf8.count <= 256, let порог = Int64(вход[3]), порог >= 0
        else { throw ОтказИстории.неверныйВход }
        let адрес = try JSONDecoder().decode(СсылкаНаВерсиюFUMA.self, from: Data(вход[2].utf8))
        let (_, история) = try открытьИсторию([вход[1]])
        let каталог = URL(filePath: вход[0], directoryHint: .isDirectory)
        let пакет = отдельныеОпределения ? каталог : каталог.appending(path: "fuma/packages/интервал-монотонных-часов")
        let интервал = try ОпределениеТемпа(Data(contentsOf: пакет.appending(path: "интервал-отметок.json")))
        let сводка = try ОпределениеТемпа(Data(contentsOf: пакет.appending(path: "темп-ветви.json")))
        let json = try вычислитьТемп(история, адрес: адрес, порог: порог, интервал: интервал, сводка: сводка)
        if нужнаКвитанция {
            try вывести(КвитанцияТемпа(схема: 1, вершина: адрес, порогПаузыНс: порог,
                                     интервал: интервал, сводка: сводка, результат: json))
        } else {
            try FileHandle.standardOutput.write(contentsOf: Data(json.utf8) + Data([10]))
        }
    }

    private static func повторитьКвитанциюТемпа(_ вход: [String]) throws {
        guard вход.count == 2, вход.allSatisfy({ $0.hasPrefix("/") })
        else { throw ОтказИстории.неверныйВход }
        let данные = try Data(contentsOf: URL(filePath: вход[1]))
        let квитанция = try JSONDecoder().decode(КвитанцияТемпа.self, from: данные)
        guard квитанция.схема == 1, квитанция.порогПаузыНс >= 0 else { throw ОтказИстории.неверныйВход }
        let (_, история) = try открытьИсторию([вход[0]])
        let json = try вычислитьТемп(история, адрес: квитанция.вершина, порог: квитанция.порогПаузыНс,
                                    интервал: квитанция.интервал, сводка: квитанция.сводка)
        guard json == квитанция.результат else { throw ОтказИстории.неверныйВход }
        try FileHandle.standardOutput.write(contentsOf: Data(json.utf8) + Data([10]))
    }

    private static func вычислитьТемп(_ история: ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>,
                                     адрес: СсылкаНаВерсиюFUMA, порог: Int64,
                                     интервал: ОпределениеТемпа, сводка: ОпределениеТемпа) throws -> String {
        let наблюдение = try история.темпТекстовойВетви(к: адрес, порогПаузы: порог,
                                                      интервал: интервал.разобрать(), сводка: сводка.разобрать())
        guard case .текст(let json) = наблюдение.результат else { throw ОтказИстории.неверныйВход }
        return json
    }

    private struct СвереннаяВерсия: Encodable {
        let версия, текущая, начало, конец: Int
        let адрес: String
    }

    private enum ОтказСверки: Error { case несовпадениеТекста }

    private static func сверитьТекст(_ текст: String, ввод: FileHandle) throws {
        var байты = текст.utf8.makeIterator()
        while let блок = try ввод.read(upToCount: 65536), !блок.isEmpty {
            for байт in блок {
                guard байты.next() == байт else { throw ОтказСверки.несовпадениеТекста }
            }
        }
        guard байты.next() == nil else { throw ОтказСверки.несовпадениеТекста }
    }

    private static func прочитать(_ аргументы: [String]) throws {
        struct АдресВерсии: Codable {
            let версия: Int
            let адрес: String
        }
        if аргументы.last == "--проверить-адрес-версии" {
            let предел = 1024
            var данные = Data()
            while let блок = try FileHandle.standardInput.read(upToCount: предел + 1 - данные.count), !блок.isEmpty {
                данные.append(блок)
                guard данные.count <= предел else { throw ОтказИстории.неверныйВход }
            }
            guard let запись = try? JSONDecoder().decode(АдресВерсии.self, from: данные),
                  try данные == данныеОтвета(запись) else { throw ОтказИстории.неверныйВход }
            let (_, история) = try открытьИсторию(Array(аргументы.dropLast()))
            guard !история.неполныйХвост, let версия = try история.версия(по: запись.адрес),
                  версия.номер == запись.версия else { throw ОтказИстории.неверныйВход }
            try вывести(["версия": версия.номер, "текущая": история.текущая])
            return
        }
        if аргументы.last == "--адрес-версии" {
            let (_, история) = try открытьИсторию(Array(аргументы.dropLast()))
            guard !история.неполныйХвост, let ссылка = история.ссылкаНаВерсию
            else { throw ОтказИстории.неверныйВход }
            let версия = try история.прочитатьВерсию(ссылка)
            try вывести(АдресВерсии(версия: версия.номер, адрес: ссылка.адрес))
            return
        }
        let сверять = аргументы.last == "--сверить-текст-stdin"
        if сверять, (4...5).contains(аргументы.count), аргументы.dropLast(2).last == "--версия" {
            let строка = аргументы[аргументы.count - 2]
            let (_, история) = try открытьИсторию(Array(аргументы.dropLast(3)))
            let версия: ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>.Версия
            if let номер = Int(строка), номер > 0, String(номер) == строка {
                версия = try история.прочитатьВерсию(номер: номер)
            } else if let найденная = try история.версия(по: строка) {
                версия = найденная
            } else {
                throw ОтказИстории.неверныйВход
            }
            guard let ссылка = история.ссылкаНаВерсию(версия.номер) else { throw ОтказИстории.неверныйВход }
            try сверитьТекст(версия.снимок.текст, ввод: .standardInput)
            try вывести(СвереннаяВерсия(версия: версия.номер, текущая: история.текущая,
                начало: версия.снимок.начало, конец: версия.снимок.конец, адрес: ссылка.адрес))
            return
        }
        let (_, история) = try открытьИсторию(сверять ? Array(аргументы.dropLast()) : аргументы)
        let снимок = история.снимок
        if сверять { try сверитьТекст(снимок.текст, ввод: .standardInput) }
        let след = try история.следКлавишиТекущейВерсии()
        let состояние = СостояниеИстории(версия: история.текущая, начало: снимок.начало, конец: снимок.конец,
            графем: try история.числоГрафемСнимка(), естьОтмена: история.отменаДоступна, естьПовтор: история.повторДоступен,
            неполныйХвост: история.неполныйХвост, естьСледКлавиши: след != nil, продолжения: история.продолжения.map(\.номер))
        try вывести(состояние)
    }

    private static func данныеОтвета(_ значение: some Encodable) throws -> Data {
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.prettyPrinted, .sortedKeys]
        return try кодировщик.encode(значение) + Data([10])
    }

    private static func вывести(_ значение: some Encodable) throws {
        try FileHandle.standardOutput.write(contentsOf: данныеОтвета(значение))
    }
}
