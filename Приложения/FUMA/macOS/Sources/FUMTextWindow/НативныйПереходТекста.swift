import Darwin
import Foundation
import FUMStructuringOperatorMemory
import os

/// Выпуски ABI v1 допускаются из ресурсов подписанного приложения.
final class НативныйПереходТекста: Sendable {
    enum Отказ: Error {
        case квитанция, артефакт, вызов, проба
    }

    private struct Выпуск: Decodable, Sendable {
        let файл, sha256: String
        let abi: Int
    }

    private struct Квитанция: Decodable, Sendable {
        let схема, графSHA256, начальная: String
        let выпуски: [String: Выпуск]
    }

    private struct Состояние {
        var образы: [String: НативныйОбразABI1] = [:]
        var отклонены: Set<String> = []
        var активная: String?
    }

    private let состояние = OSAllocatedUnfairLock(uncheckedState: Состояние())
    private let каталог: URL
    private let квитанция: Квитанция

    static func изРесурсовПриложения(граф: Data) throws -> НативныйПереходТекста? {
        let приложение = Bundle.main
        guard приложение.bundleURL.pathExtension == "app", let ресурсы = приложение.resourceURL else { return nil }
        let каталог = ресурсы.appending(path: "Нативный-переход-текста", directoryHint: .isDirectory)
        let квитанция = каталог.appending(path: "квитанция.json")
        guard FileManager.default.fileExists(atPath: квитанция.path) else { return nil }
        try НативныйОбразABI1.проверитьПодпись(приложение.bundleURL)
        return try НативныйПереходТекста(каталог: каталог, граф: граф)
    }

    private init(каталог: URL, граф: Data) throws {
        self.каталог = каталог
        let путь = каталог.appending(path: "квитанция.json")
        let bytes = try НативныйОбразABI1.прочитать(путь, предел: 16_384)
        квитанция = try JSONDecoder().decode(Квитанция.self, from: bytes)
        guard квитанция.схема == "fuma.нативный-переход-текста.1",
              квитанция.графSHA256 == НативныйОбразABI1.отпечаток(граф),
              (1...2).contains(квитанция.выпуски.count),
              квитанция.выпуски[квитанция.начальная] != nil,
              Set(квитанция.выпуски.values.map(\.файл)).count == квитанция.выпуски.count
        else { throw Отказ.квитанция }
    }

    var начальная: String { квитанция.начальная }
    var версии: [String] { квитанция.выпуски.keys.sorted() }
    var активнаяВерсия: String? { состояние.withLockUnchecked { $0.активная } }

    func пробы(граф: ОпределениеОператора) throws -> [(Data, Data)] {
        let входы = try JSONDecoder().decode([String].self,
            from: НативныйОбразABI1.прочитать(каталог.appending(path: "пробы.json"), предел: 65_536))
        guard (2...16).contains(входы.count) else { throw Отказ.проба }
        return try входы.map { вход in
            let результат = try AutomationExecutor.выполнить(граф, вход: .текст(вход)).результат
            guard case .текст(let ответ) = результат else { throw Отказ.проба }
            return (Data(вход.utf8), Data(ответ.utf8))
        }
    }

    func активировать(_ версия: String, пробы: [(Data, Data)], записать: () throws -> Void) throws {
        guard !пробы.isEmpty, let выпуск = квитанция.выпуски[версия] else { throw Отказ.квитанция }
        try состояние.withLockUnchecked { текущее in
            guard !текущее.отклонены.contains(версия) else { throw Отказ.вызов }
            if текущее.активная == версия { return }
            if текущее.образы[версия] == nil {
                let образ = try загрузить(выпуск)
                do {
                    for (вход, ожидание) in пробы {
                        let ответ = try образ.исполнить(вход)
                        guard ответ.статус == 0, ответ.байты == ожидание else { throw Отказ.проба }
                        _ = try JSONDecoder().decode(ПереходТекстаFUMA.self, from: ответ.байты)
                    }
                } catch {
                    dlclose(образ.адрес)
                    текущее.отклонены.insert(версия)
                    throw error
                }
                // Уже применявшиеся образы остаются загруженными до завершения процесса.
                текущее.образы[версия] = образ
            }
            try записать()
            текущее.активная = версия
        }
    }

    func исполнить(_ вход: Data) throws -> ВводТекстаFUMA.ОтветИсполнителя? {
        try состояние.withLockUnchecked { текущее in
            guard let версия = текущее.активная, let образ = текущее.образы[версия] else { return nil }
            let ответ: (статус: UInt32, байты: Data)
            do {
                ответ = try образ.исполнить(вход)
                if ответ.статус == 0 {
                    _ = try JSONDecoder().decode(ПереходТекстаFUMA.self, from: ответ.байты)
                    return .снимок(ответ.байты)
                }
                guard let код = String(data: ответ.байты, encoding: .utf8), !код.contains("\0")
                else { throw Отказ.вызов }
            } catch {
                текущее.отклонены.insert(версия)
                текущее.активная = nil
                throw error
            }
            return .отказ(String(decoding: ответ.байты, as: UTF8.self))
        }
    }

    private func загрузить(_ выпуск: Выпуск) throws -> НативныйОбразABI1 {
        guard !выпуск.файл.hasPrefix("."), !выпуск.файл.contains("/"), выпуск.файл.hasSuffix(".dylib")
        else { throw Отказ.артефакт }
        return try НативныйОбразABI1(каталог.appending(path: выпуск.файл), abi: выпуск.abi,
            sha256: выпуск.sha256, идентификатор: "org.fum.native-module.text-transition")
    }
}
