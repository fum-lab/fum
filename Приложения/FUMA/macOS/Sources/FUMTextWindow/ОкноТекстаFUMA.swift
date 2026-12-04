import AppKit
import CoreGraphics
import Foundation
import FUMStructuringOperatorMemory
import SwiftUI
import ИсторияВерсий

struct ОкноТекстаFUMA: App {
    private let запуск = Result { try СеансОкнаТекста(аргументы: CommandLine.arguments) }

    var body: some Scene {
        Window("Редактор FUMA", id: "fuma-text-editor") {
            switch запуск {
            case .success(let сеанс):
                ПоверхностьТекста(сеанс: сеанс)
                    .onAppear {
                        NSApplication.shared.setActivationPolicy(.regular)
                        NSApplication.shared.activate()
                    }
            case .failure(let ошибка):
                Text("Редактор FUMA: \(String(describing: ошибка))")
                    .padding(24)
            }
        }
        .windowResizability(.contentSize)
    }
}

@MainActor
final class СеансОкнаТекста: ObservableObject {
    enum Раскладка: String, CaseIterable {
        case латиница, кириллица
    }

    private enum Отказ: Error {
        case нуженПутьКРепозиторию
        case нуженАбсолютныйКаталогИсторииВнеРепозитория
        case изображение
    }

    @Published private(set) var кадр: CGImage
    @Published private(set) var состояние = "Первый кадр"
    @Published var раскладка = Раскладка.латиница

    var поиск: ПоискLEAPFUMA? { память.поиск }
    var номерВерсии: Int { редактор.номерВерсии }
    var можноОтменить: Bool { редактор.можноОтменить }
    var можноПовторить: Bool { редактор.можноПовторить }
    var продолжения: [ХранилищеВерсийFUMA<СнимокТекстовогоРедактораFUMA>.Версия] { редактор.продолжения }

    private static let ширина = 640
    private static let высота = 110
    private let растр: РендерСтрокиMetal
    private let таблицы: [Раскладка: ТаблицаКлавишFUMA]
    private let редактор: РедакторСИсториейFUMA
    private var память: ПамятьРедактораFUMA { редактор.память }
    private var подтверждённыйКадр: CGImage
    private var номерСобытия = 0
    private var номерКадра = 1

    init(аргументы: [String]) throws {
        guard [2, 4].contains(аргументы.count), аргументы[1].hasPrefix("/") else { throw Отказ.нуженПутьКРепозиторию }
        let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        var каталог: URL?
        if аргументы.count == 4 {
            guard аргументы[2] == "--история", аргументы[3].hasPrefix("/") else {
                throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория
            }
            let адрес = URL(filePath: аргументы[3], directoryHint: .isDirectory)
            var отношение: FileManager.URLRelationship = .other
            try FileManager.default.getRelationship(&отношение, ofDirectoryAt: корень, toItemAt: адрес)
            guard отношение == .other else { throw Отказ.нуженАбсолютныйКаталогИсторииВнеРепозитория }
            каталог = адрес
        }

        func данные(_ путь: String) throws -> Data {
            try Data(contentsOf: корень.appending(path: путь))
        }

        func программа(_ путь: String) throws -> ОпределениеОператора {
            try ОпределениеОператора.разобрать(данные("fuma/packages/" + путь))
        }

        таблицы = try Dictionary(uniqueKeysWithValues: Раскладка.allCases.map { раскладка in
            let таблица = try ТаблицаКлавишFUMA(данные("fuma/packages/раскладка-клавиатуры/\(раскладка.rawValue).json"))
            return (раскладка, таблица)
        })
        let ввод = try ВводРедактораFUMA(
            ввод: ВводТекстаFUMA(назначение: программа("раскладка-клавиатуры/определение.json"),
                переход: программа("текстовый-буфер/переход.json")),
            маршрут: программа("текстовый-буфер/маршрут-клавиши.json"),
            поиск: программа("текстовый-буфер/поиск-leap.json"),
            команды: ТаблицаКлавишFUMA(данные("fuma/packages/раскладка-клавиатуры/команды-leap.json")))
        растр = try РендерСтрокиMetal(
            шрифт: данные("Приложения/FUMA/Операторы/Шрифт/Ресурсы/Synthax-Regular.ttf"),
            метрики: программа("метрики-ttf/определение.json"),
            контур: программа("контур-ttf/определение.json"),
            размещение: программа("текстовый-буфер/кадр-строки.json"),
            шейдер: программа("растр-metal/определение.json"))
        let начало = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: "", начало: 0, конец: 0))
        let история = try ХранилищеВерсийFUMA(программа: программа("история-версий/переход.json"),
            основание: СнимокТекстовогоРедактораFUMA(начало), профиль: "текстовый-буфер.1", каталог: каталог)
        let редактор = РедакторСИсториейFUMA(ввод: ввод, история: история)
        self.редактор = редактор
        let первый = try Self.изображение(редактор.память.текст, растр: растр)
        кадр = первый
        подтверждённыйКадр = первый
        if редактор.неполныйХвост {
            состояние = "Восстановлена версия \(номерВерсии) · неполный хвост истории"
        } else if номерВерсии != 0 {
            состояние = "Восстановлена версия \(номерВерсии) · выделение \(память.текст.начало)…\(память.текст.конец)"
        }
    }

    func потерянФокус() {
        guard память.поиск != nil else { return }
        _ = принять(клавиша: 0, фаза: .потеряФокуса, модификаторы: 0)
    }

    func принять(клавиша: Int, фаза: СобытиеКлавишиFUMA.Фаза, модификаторы: Int) -> Bool {
        номерСобытия += 1
        guard let таблица = таблицы[раскладка] else { return false }
        let событие = СобытиеКлавишиFUMA(номер: номерСобытия, клавиша: клавиша,
            фаза: фаза, модификаторы: модификаторы)
        let былПоиск = поиск != nil
        do {
            var новыйКадр: CGImage?
            let переход = try редактор.принять(событие, раскладка: таблица) { текст in
                новыйКадр = try Self.изображение(текст, растр: растр)
            }
            if переход.завершённыйШаг {
                подтверждённыйКадр = новыйКадр ?? кадр
            }
            if let новыйКадр {
                кадр = новыйКадр
                номерКадра += 1
            }
            let ввод = "Событие \(номерСобытия) · клавиша \(клавиша) · \(фаза.rawValue)"
            let кадр = "состояние \(память.текст.номер) · кадр \(номерКадра)"
            let курсор = "выделение \(память.текст.начало)…\(память.текст.конец)"
            состояние = "\(ввод) · \(кадр) · \(курсор) · \(переход.исход)"
            return переход.перехвачено
        } catch {
            if былПоиск {
                редактор.вернутьПодтверждённое()
                кадр = подтверждённыйКадр
                номерКадра += 1
            }
            let причина = (error as? ОшибкаИсполнения)?.код ?? String(describing: type(of: error))
            состояние = "Событие \(номерСобытия) · отказ \(причина) · состояние \(память.текст.номер) · кадр \(номерКадра)"
            return былПоиск
        }
    }

    func перейти(_ команда: КомандаИсторииFUMA, ветвь: Int? = nil) {
        guard поиск == nil else { return }
        do {
            var новыйКадр: CGImage?
            let итог = try редактор.перейти(команда, ветвь: ветвь) { текст in
                новыйКадр = try Self.изображение(текст, растр: растр)
            }
            if let новыйКадр {
                кадр = новыйКадр
                подтверждённыйКадр = новыйКадр
                номерКадра += 1
            }
            состояние = "\(итог.rawValue) · версия \(номерВерсии) · кадр \(номерКадра) · выделение \(память.текст.начало)…\(память.текст.конец)"
        } catch {
            состояние = "История · отказ \(String(describing: error)) · версия \(номерВерсии)"
        }
    }

    private static func изображение(_ память: ПамятьТекстаFUMA, растр: РендерСтрокиMetal) throws -> CGImage {
        let маска = try растр.маска(память.текст, выделение: память.начало..<память.конец,
            ширина: ширина, высота: высота, размер: 36, х: 16, база: 33)
        var строки = Data(capacity: маска.count)
        for y in (0..<высота).reversed() {
            let начало = y * ширина
            строки.append(contentsOf: маска[начало..<(начало + ширина)])
        }
        guard let буфер = CGDataProvider(data: строки as CFData),
              let изображение = CGImage(width: ширина, height: высота, bitsPerComponent: 8,
                  bitsPerPixel: 8, bytesPerRow: ширина, space: CGColorSpaceCreateDeviceGray(),
                  bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.none.rawValue),
                  provider: буфер, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        else { throw Отказ.изображение }
        return изображение
    }
}
