import CoreGraphics
import Foundation
import ImageIO
import ScreenCaptureKit
import UniformTypeIdentifiers
import КонтейнерНаблюдений

@MainActor
enum СнимокДисплея {
    struct ЯвныйЗапрос: Codable, Sendable {
        let событие: UUID
        let времяНс: UInt64
        let дисплей: UInt32
    }

    struct Растр: Codable, Sendable {
        let запрос: ЯвныйЗапрос
        let областьДисплея: CGRect
        let ширина, высота: Int
        let png: Data

        func сохранить(в сегмент: Сегмент) throws {
            _ = try сегмент.добавить(.init(идентификатор: запрос.событие.uuidString, тип: "растр-дисплея"),
                                     данные: PropertyListEncoder().encode(self))
        }

        static func прочитать(_ адрес: UUID, из сегмента: Сегмент) throws -> Self {
            let растр = try PropertyListDecoder().decode(Self.self, from: сегмента.извлечь(адрес.uuidString))
            guard растр.запрос.событие == адрес else { throw Ошибка.кодирование }
            return растр
        }
    }

    enum Ошибка: Error {
        case нетДоступа, нетДисплея, изменилсяДисплей, размер, кодирование
    }

    static func захватить(_ запрос: ЯвныйЗапрос) async throws -> Растр {
        guard CGPreflightScreenCaptureAccess() else { throw Ошибка.нетДоступа }
        guard CGDisplayIsActive(запрос.дисплей) != 0 else { throw Ошибка.нетДисплея }
        let доступное = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: true)
        guard let дисплей = доступное.displays.first(where: { $0.displayID == запрос.дисплей })
        else { throw Ошибка.нетДисплея }
        let область = CGDisplayBounds(дисплей.displayID)
        let размер = пиксели(дисплей.displayID)
        let (ширина, высота) = размер
        guard (1...16_384).contains(ширина), (1...16_384).contains(высота) else { throw Ошибка.размер }
        let фильтр = SCContentFilter(display: дисплей, excludingWindows: [])
        let настройки = SCStreamConfiguration()
        настройки.width = ширина
        настройки.height = высота
        настройки.showsCursor = false
        let изображение = try await SCScreenshotManager.captureImage(contentFilter: фильтр, configuration: настройки)
        guard CGDisplayBounds(дисплей.displayID) == область, изображение.width == ширина,
              изображение.height == высота, пиксели(дисплей.displayID) == размер else { throw Ошибка.изменилсяДисплей }
        return try упаковать(изображение, запрос: запрос, область: область)
    }

    private static func пиксели(_ id: UInt32) -> (Int, Int) {
        let режим = CGDisplayCopyDisplayMode(id)
        return (режим?.pixelWidth ?? CGDisplayPixelsWide(id), режим?.pixelHeight ?? CGDisplayPixelsHigh(id))
    }

    static func упаковать(_ изображение: CGImage, запрос: ЯвныйЗапрос, область: CGRect) throws -> Растр {
        let данные = NSMutableData()
        guard let запись = CGImageDestinationCreateWithData(данные, UTType.png.identifier as CFString, 1, nil)
        else { throw Ошибка.кодирование }
        CGImageDestinationAddImage(запись, изображение, nil)
        guard CGImageDestinationFinalize(запись) else { throw Ошибка.кодирование }
        return Растр(запрос: запрос, областьДисплея: область,
                     ширина: изображение.width, высота: изображение.height, png: данные as Data)
    }
}
