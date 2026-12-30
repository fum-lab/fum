import Darwin
import Foundation
import ПланировщикПроцессов

private struct Создание: Decodable {
    let блок: БлокУправленияПроцессом
    let зависимости: [String]
}

private func вход<T: Decodable>(_ тип: T.Type) throws -> T {
    try JSONDecoder().decode(тип, from: ХранилищеСнимка.прочитатьОграниченно(.standardInput))
}

private func текст() throws -> String {
    let байты = try ХранилищеСнимка.прочитатьОграниченно(.standardInput)
    guard let строка = String(data: байты, encoding: .utf8) else { throw Отказ.невернаяКоманда }
    return строка
}

private func вызов(_ аргументы: ArraySlice<String>) throws -> СистемныйВызов {
    let команда = Array(аргументы)
    switch команда.first {
    case "создать" where команда.count == 1:
        let постановка = try вход(Создание.self)
        return .создать(постановка.блок, постановка.зависимости)
    case "обновить" where команда.count == 1:
        return .обновить(try вход(БлокУправленияПроцессом.self))
    case "диспетчеризовать" where команда.count == 1:
        return .диспетчеризовать
    case "распределить" where команда.count == 1:
        return .распределитьУниверсально(try вход(РеестрУниверсальныхИсполнителей.self))
    case "отложить-назначение" where команда.count == 3:
        guard let версия = UInt64(команда[2]) else { throw Отказ.невернаяКоманда }
        return .отложитьНазначение(команда[1], версия, try текст())
    case "передать-назначение" where команда.count == 4:
        guard let версия = UInt64(команда[2]) else { throw Отказ.невернаяКоманда }
        return .передатьНазначение(команда[1], версия, команда[3])
    case "привязать-сеанс" where команда.count == 4:
        guard let чат = UUID(uuidString: команда[3]) else { throw Отказ.невернаяКоманда }
        return .привязатьСеанс(команда[1], .init(ветка: команда[2], чат: чат))
    case "перенести-сеансы-карточек" where команда.count == 1:
        return .перенестиСеансыКарточек(try вход([ПривязкаСеансаКарточки].self))
    case "закрепить-последовательный-сеанс", "сократить-ветку-сеанса", "вернуть-master-сеанса":
        guard команда.count == 2, let чат = UUID(uuidString: команда[1]) else { throw Отказ.невернаяКоманда }
        let сеанс = СеансCodex(ветка: try текущаяВетка(), чат: чат)
        if команда[0] == "вернуть-master-сеанса" { return .вернутьMasterСеанса(сеанс) }
        return команда[0] == "сократить-ветку-сеанса"
            ? .сократитьВеткуСеанса(сеанс) : .закрепитьПоследовательныйСеанс(сеанс)
    case "требовать-сеансы-карточек" where команда.count == 1:
        return .требоватьСеансыКарточек
    case "из-сеанса" where команда.count >= 3:
        guard let чат = UUID(uuidString: команда[1]), команда[2] != "из-сеанса"
        else { throw Отказ.невернаяКоманда }
        return .изСеанса(.init(ветка: try текущаяВетка(), чат: чат), try вызов(команда.dropFirst(2)))
    case "остановить-раздачу" where команда.count == 1:
        return .остановитьРаздачу
    case "сдать-назначение", "начать-назначенную-команду", "завершить-назначенную-команду", "эффекта-назначения-не-было":
        guard команда.count >= 4, let версия = UInt64(команда[2]) else { throw Отказ.невернаяКоманда }
        let действие: ДействиеНазначения
        if команда[0] == "сдать-назначение" {
            guard команда.count == 4 else { throw Отказ.невернаяКоманда }
            действие = .сдать(try текст())
        } else {
            guard команда.count == 5, let запуск = UUID(uuidString: команда[4]) else { throw Отказ.невернаяКоманда }
            switch команда[0] {
            case "начать-назначенную-команду": действие = .начать(запуск)
            case "завершить-назначенную-команду": действие = .завершить(запуск, try текст())
            default: действие = .эффектаНеБыло(запуск, try текст())
            }
        }
        return .действиеНазначения(команда[1], версия, команда[3], действие)
    case "ожидать-критерия" where команда.count == 2:
        return .ожидатьКритерия(команда[1])
    case "контекст" where команда.count == 2:
        return .сохранитьКонтекст(команда[1], try текст())
    case "переключить" where команда.count == 2:
        return .переключить(команда[1])
    case "прервать" where команда.count == 1:
        return .прервать(try вход(БлокУправленияПроцессом.self))
    case "зависимости" where команда.count == 2:
        return .изменитьЗависимости(команда[1], try вход([String].self))
    case "завершить-процесс":
        guard команда.count == 4 else { throw Отказ.нужнаПроцедура }
        let процедура = try Процедура.изGit(команда[2], вклад: команда[3], корень: FileManager.default.currentDirectoryPath)
        return .завершитьПроцесс(команда[1], try текст(), процедура)
    case "отменить-процесс" where команда.count == 2:
        return .отменитьПроцесс(команда[1], try текст())
    case "начать-команду", "завершить-команду", "эффекта-не-было":
        guard команда.count == 3, let запуск = UUID(uuidString: команда[2])
        else { throw Отказ.невернаяКоманда }
        if команда[0] == "начать-команду" { return .начатьКоманду(команда[1], запуск) }
        if команда[0] == "завершить-команду" { return .завершитьКоманду(команда[1], запуск, try текст()) }
        return .подтвердитьОтсутствиеЭффекта(команда[1], запуск, try текст())
    default:
        throw Отказ.невернаяКоманда
    }
}

private func выполнить(_ аргументы: [String]) throws -> Планировщик {
    guard аргументы.count >= 2 else { throw Отказ.невернаяКоманда }
    if аргументы[0] == "--история" {
        guard аргументы.count >= 3 else { throw Отказ.невернаяКоманда }
        if аргументы.count == 3, аргументы[2] == "показать" {
            return try ИсторияДиспетчера.выполнить(аргументы[1])
        }
        guard аргументы.count >= 4, let номер = UInt64(аргументы[2]) else { throw Отказ.невернаяКоманда }
        let запрос = try вызов(аргументы.dropFirst(3))
        return try ИсторияДиспетчера.выполнить(аргументы[1], запрос: (запрос, номер),
            кореньДиалога: FileManager.default.currentDirectoryPath)
    }
    let хранилище = try ХранилищеСнимка(путь: аргументы[0])
    switch аргументы[1] {
    case "инициализировать" where аргументы.count == 3:
        guard let политика = Политика(rawValue: аргументы[2]) else { throw Отказ.невернаяКоманда }
        return try хранилище.создать(политика: политика)
    case "показать" where аргументы.count == 2:
        return try хранилище.прочитать()
    default:
        guard let поколение = UInt64(аргументы[1]), аргументы.count >= 3 else { throw Отказ.невернаяКоманда }
        let запрос = try вызов(аргументы.dropFirst(2))
        return try хранилище.применить(запрос, поколение: поколение,
            кореньДиалога: FileManager.default.currentDirectoryPath)
    }
}

private func текущаяВетка() throws -> String {
    let git = Process()
    let вывод = Pipe()
    git.executableURL = URL(fileURLWithPath: "/usr/bin/git")
    git.arguments = ["symbolic-ref", "--quiet", "HEAD"]
    git.environment = ["PATH": "/usr/bin:/bin", "LC_ALL": "C", "GIT_OPTIONAL_LOCKS": "0"]
    git.standardInput = FileHandle.nullDevice
    git.standardError = FileHandle.nullDevice
    git.standardOutput = вывод
    try git.run()
    let данные = вывод.fileHandleForReading.readDataToEndOfFile()
    git.waitUntilExit()
    guard git.terminationStatus == 0, let ветка = String(data: данные, encoding: .utf8),
          ветка.hasPrefix("refs/heads/") else { throw Отказ.невернаяКоманда }
    return ветка.trimmingCharacters(in: .newlines)
}

do {
    let аргументы = Array(CommandLine.arguments.dropFirst())
    let результат: any Encodable
    if (1...2).contains(аргументы.count), аргументы.first == "сверить-указатель" {
        результат = try УказательКарточек.сверить(
            FileHandle.standardInput.readToEnd() ?? Data(),
            корень: URL(fileURLWithPath: FileManager.default.currentDirectoryPath),
            запрос: аргументы.dropFirst().first ?? "")
    } else if аргументы.count == 4, аргументы[0] == "--история", аргументы[2] == "работа-сеанса" {
        guard let чат = UUID(uuidString: аргументы[3]) else { throw Отказ.невернаяКоманда }
        let снимок = try ИсторияДиспетчера.выполнить(аргументы[1])
        результат = try снимок.работаСеанса(.init(ветка: текущаяВетка(), чат: чат))
    } else if аргументы.count >= 4, аргументы[0] == "--история", аргументы[2] == "работа" {
        let чат: UUID?
        if аргументы.count == 4 {
            чат = nil
        } else {
            guard аргументы.count == 5, let uuid = UUID(uuidString: аргументы[4]) else { throw Отказ.невернаяКоманда }
            чат = uuid
        }
        let снимок = try ИсторияДиспетчера.выполнить(аргументы[1])
        результат = try снимок.работа(исполнитель: аргументы[3], ветка: текущаяВетка(), чат: чат)
    } else {
        результат = try выполнить(аргументы)
    }
    let кодировщик = JSONEncoder()
    кодировщик.outputFormatting = [.sortedKeys]
    try FileHandle.standardOutput.write(contentsOf: кодировщик.encode(результат) + Data([10]))
} catch let отказ as Отказ {
    try? FileHandle.standardError.write(contentsOf: Data("\(отказ.rawValue)\n".utf8))
    exit(1)
} catch {
    try? FileHandle.standardError.write(contentsOf: Data("ошибка-чтения-или-записи\n".utf8))
    exit(1)
}
