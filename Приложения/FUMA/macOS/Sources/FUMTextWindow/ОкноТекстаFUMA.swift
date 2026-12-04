import AppKit
import CoreGraphics
import Foundation
import FUMStructuringOperatorMemory
import SwiftUI

@main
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
        case изображение
    }

    @Published private(set) var кадр: CGImage
    @Published private(set) var состояние = "Первый кадр"
    @Published var раскладка = Раскладка.латиница

    var поиск: ПоискLEAPFUMA? { память.поиск }

    private static let ширина = 640
    private static let высота = 110
    private let ввод: ВводРедактораFUMA
    private let растр: РендерСтрокиMetal
    private let таблицы: [Раскладка: ТаблицаКлавишFUMA]
    private var память = ПамятьРедактораFUMA(текст: .init(номер: 0, текст: "", начало: 0, конец: 0))
    private var номерСобытия = 0
    private var номерКадра = 1

    init(аргументы: [String]) throws {
        guard аргументы.count == 2, аргументы[1].hasPrefix("/") else { throw Отказ.нуженПутьКРепозиторию }
        let корень = URL(filePath: аргументы[1], directoryHint: .isDirectory)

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
        ввод = try ВводРедактораFUMA(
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
        кадр = try Self.изображение(память.текст, растр: растр)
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
        do {
            let переход = try ввод.принять(событие, раскладка: таблица, после: память)
            if переход.изменилось {
                кадр = try Self.изображение(переход.память.текст, растр: растр)
                номерКадра += 1
            }
            память = переход.память
            let ввод = "Событие \(номерСобытия) · клавиша \(клавиша) · \(фаза.rawValue)"
            let кадр = "состояние \(память.текст.номер) · кадр \(номерКадра)"
            let курсор = "выделение \(память.текст.начало)…\(память.текст.конец)"
            состояние = "\(ввод) · \(кадр) · \(курсор) · \(переход.исход)"
            return переход.перехвачено
        } catch {
            let причина = (error as? ОшибкаИсполнения)?.код ?? String(describing: type(of: error))
            состояние = "Событие \(номерСобытия) · отказ \(причина) · состояние \(память.текст.номер) · кадр \(номерКадра)"
            return память.поиск != nil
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
