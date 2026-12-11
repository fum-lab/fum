import Foundation
import CoreGraphics
import ImageIO
import КонтейнерНаблюдений

@MainActor
struct СнимокОбластейВнимания: Codable {
    enum Состояние: String, Codable {
        case область, внеДисплея, рамкаНедоступна, окнаНедоступны
    }

    struct Окно: Codable, Equatable {
        let pid: Int
        let номер: Int?
        let состояние: Состояние
        let адрес: ОбластьДисплея.Адрес?
    }

    enum Ошибка: Error {
        case неизвестныйСнимокAX, несовпадениеДисплея, неверныйАдрес
    }

    private struct РамкаAX: Codable {
        let x, y, width, height: Double

        var прямоугольник: CGRect {
            CGRect(x: x, y: y, width: width, height: height)
        }
    }

    private struct ДисплейAX: Decodable {
        let id: UInt32
        let x, y, width, height: Double
        let pixelWidth, pixelHeight: Int

        var прямоугольник: CGRect {
            CGRect(x: x, y: y, width: width, height: height)
        }
    }

    private struct ПриложениеAX: Decodable {
        struct ОкноAX: Decodable {
            let frame: РамкаAX?
        }
        let pid: Int
        let windowsReadable: Bool
        let windows: [ОкноAX]
    }

    private struct СнимокAX: Decodable {
        let schema, timestamp, status: String
        let displays: [ДисплейAX]?
        let applications: [ПриложениеAX]
    }

    private struct Вход: Codable {
        let pid: Int
        let номер: Int?
        let рамка: РамкаAX?
    }

    let растр: СнимокДисплея.Растр
    let статусAX: String
    let времяAX: String
    let окна: [Окно]
    private let определение: Data
    private let входы: [Вход]
    private var сценаСобытия: СценаДляУвеличения?

    static func захватить(_ запрос: СнимокДисплея.ЯвныйЗапрос, определение: Data,
                          получитьПоказанияAX: () async throws -> Data, в сегмент: Сегмент) async throws -> Self {
        let растр = try await СнимокДисплея.захватить(запрос)
        let снимок = try Self(растр: растр, показанияAX: await получитьПоказанияAX(), определение: определение)
        try снимок.сохранить(в: сегмент)
        return снимок
    }

    static func захватить(_ геометрия: ГеометрияПредъявленнойСцены, номерОкна: Int, определение: Data,
                          получитьПоказанияAX: () async throws -> Data, в сегмент: Сегмент) async throws -> Self {
        let растр = try await СнимокДисплея.захватить(геометрия.запрос)
        let снимок = try Self(растр: растр, показанияAX: await получитьПоказанияAX(), определение: определение)
        let связанный = try снимок.связатьГеометрию(геометрия, номерОкна: номерОкна)
        try связанный.сохранить(в: сегмент)
        return связанный
    }

    func связатьДоступнуюГеометрию(_ геометрия: ГеометрияПредъявленнойСцены) throws -> Self {
        guard геометрия.запрос == растр.запрос else { throw Ошибка.неверныйАдрес }
        let кандидаты = окна.compactMap { окно -> Self? in
            guard окно.pid == геометрия.pid, let номер = окно.номер, окно.адрес != nil else { return nil }
            return try? связатьГеометрию(геометрия, номерОкна: номер)
        }
        guard кандидаты.count == 1, let снимок = кандидаты.first else { return self }
        return снимок
    }

    init(растр: СнимокДисплея.Растр, показанияAX: Data, определение: Data) throws {
        let ax = try JSONDecoder().decode(СнимокAX.self, from: показанияAX)
        guard ax.schema == "fum.ax-snapshot.1", !ax.timestamp.isEmpty else { throw Ошибка.неизвестныйСнимокAX }
        if ax.status == "ok" {
            let дисплеи = ax.displays?.filter { $0.id == растр.запрос.дисплей } ?? []
            guard дисплеи.count == 1, let дисплей = дисплеи.first,
                  дисплей.прямоугольник == растр.областьДисплея,
                  дисплей.pixelWidth == растр.ширина, дисплей.pixelHeight == растр.высота
            else { throw Ошибка.несовпадениеДисплея }
        }
        self.растр = растр
        self.определение = определение
        времяAX = ax.timestamp
        статусAX = ax.status
        входы = ax.status == "ok" ? ax.applications.flatMap { приложение -> [Вход] in
            guard приложение.windowsReadable else { return [.init(pid: приложение.pid, номер: nil, рамка: nil)] }
            return приложение.windows.enumerated().map {
                .init(pid: приложение.pid, номер: $0.offset, рамка: $0.element.frame)
            }
        } : []
        окна = try Self.спроецировать(входы, на: растр, определение: определение)
    }

    func сохранить(в сегмент: Сегмент) throws {
        _ = try сегмент.добавить(.init(идентификатор: растр.запрос.событие.uuidString, тип: "дисплей-и-области"),
                                 данные: PropertyListEncoder().encode(self))
    }

    static func повторить(_ адрес: UUID, из сегмента: Сегмент) throws -> Self {
        let снимок = try PropertyListDecoder().decode(Self.self, from: сегмента.извлечь(адрес.uuidString))
        guard снимок.растр.запрос.событие == адрес,
              снимок.окна == (try спроецировать(снимок.входы, на: снимок.растр, определение: снимок.определение))
        else { throw Ошибка.неверныйАдрес }
        return снимок
    }

    func прочитатьОбласть(_ адрес: ОбластьДисплея.Адрес) throws -> CGImage {
        guard адрес.снимок == растр.запрос.событие, окна.contains(where: { $0.адрес == адрес }),
              let источник = CGImageSourceCreateWithData(растр.png as CFData, nil),
              let изображение = CGImageSourceCreateImageAtIndex(источник, 0, nil),
              изображение.width == растр.ширина, изображение.height == растр.высота
        else { throw Ошибка.неверныйАдрес }
        let p = адрес.область
        guard let область = изображение.cropping(to: CGRect(x: p.слева, y: p.сверху,
              width: p.справа - p.слева, height: p.снизу - p.сверху))
        else { throw Ошибка.неверныйАдрес }
        return область
    }

    func связатьГеометрию(_ геометрия: ГеометрияПредъявленнойСцены, номерОкна: Int) throws -> Self {
        guard геометрия.запрос == растр.запрос, геометрия.кадр > 0 else { throw Ошибка.неверныйАдрес }
        let граф = try ОбластьДисплея(определение: определение)
        let проекция = try граф.вычислить(геометрия.рамка, дисплей: растр.областьДисплея,
                                         пикселей: .init(растр.ширина, растр.высота))
        guard растр.областьДисплея.contains(геометрия.рамка), case .область(let полотно) = проекция,
              полотно.справа - полотно.слева == геометрия.ширина,
              полотно.снизу - полотно.сверху == геометрия.высота
        else { throw Ошибка.неверныйАдрес }
        let окно = СценаДляУвеличения.Окно(pid: геометрия.pid, номер: номерОкна)
        let область = try областьСцены(окно).область
        guard область.содержит(полотно) || полотно.содержит(область)
        else { throw Ошибка.неверныйАдрес }
        var связанный = self
        связанный.сценаСобытия = .init(снимок: растр.запрос.событие, окно: окно, кадр: геометрия.кадр,
                                      полотно: полотно, сцена: геометрия.сцена, редакция: геометрия.редакция)
        return связанный
    }

    var номерКадраСцены: Int? { сценаСобытия?.кадр }

    func увеличитьОбластьСцены(_ адрес: ОбластьДисплея.Адрес, окно: СценаДляУвеличения.Окно,
                                из сегмента: Сегмент, масштаб: Int) throws -> СценаДляУвеличения.Рендер {
        let область = try областьСцены(окно)
        guard адрес.снимок == область.снимок, область.область.содержит(адрес.область)
        else { throw Ошибка.неверныйАдрес }
        let сцена: СценаДляУвеличения
        if let сценаСобытия {
            guard сценаСобытия.окно == окно else { throw Ошибка.неверныйАдрес }
            сцена = сценаСобытия
        } else {
            сцена = try СценаДляУвеличения.прочитать(адрес.снимок, окно: окно, из: сегмента)
        }
        guard сцена.полотно.содержит(адрес.область) else { throw Ошибка.неверныйАдрес }
        return try сцена.перерисовать(адрес, масштаб: масштаб)
    }

    private func областьСцены(_ окно: СценаДляУвеличения.Окно) throws -> ОбластьДисплея.Адрес {
        let совпадения = окна.filter { $0.pid == окно.pid && $0.номер == окно.номер }
        guard совпадения.count == 1, let адрес = совпадения.first?.адрес,
              адрес.снимок == растр.запрос.событие else { throw Ошибка.неверныйАдрес }
        return адрес
    }

    private static func спроецировать(_ входы: [Вход], на растр: СнимокДисплея.Растр,
                                      определение: Data) throws -> [Окно] {
        let граф = try ОбластьДисплея(определение: определение)
        return try входы.map { вход in
            let проекция = try граф.вычислить(вход.рамка?.прямоугольник, дисплей: растр.областьДисплея,
                                             пикселей: .init(растр.ширина, растр.высота))
            let состояние: Состояние
            switch проекция {
            case .нетДоступа: состояние = вход.номер == nil ? .окнаНедоступны : .рамкаНедоступна
            case .внеДисплея: состояние = .внеДисплея
            case .область: состояние = .область
            }
            return .init(pid: вход.pid, номер: вход.номер, состояние: состояние,
                         адрес: проекция.адрес(снимок: растр.запрос.событие))
        }
    }
}
