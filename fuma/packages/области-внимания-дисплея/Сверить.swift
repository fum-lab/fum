import Foundation
import CoreGraphics
import ImageIO
import КонтейнерНаблюдений

@main
struct Сверить {
    @MainActor static func main() async throws {
        let аргументы = CommandLine.arguments
        let оператор = try ОбластьДисплея(определение: Data(contentsOf: URL(filePath: аргументы[1])))
        let дисплей = CGRect(x: -100, y: -50, width: 100, height: 50)
        let размер = SIMD2(200, 150)
        func область(_ x0: Int, _ y0: Int, _ x1: Int, _ y1: Int) -> ОбластьДисплея.Проекция {
            .область(.init(слева: x0, сверху: y0, справа: x1, снизу: y1))
        }
        let случаи: [(CGRect?, ОбластьДисплея.Проекция)] = [
            (дисплей, область(0, 0, 200, 150)),
            (CGRect(x: -110, y: -55, width: 20, height: 15), область(0, 0, 20, 30)),
            (CGRect(x: -10, y: -10, width: 20, height: 20), область(180, 120, 200, 150)),
            (CGRect(x: -99.75, y: -49.75, width: 0.5, height: 0.5), область(0, 0, 2, 3)),
            (CGRect(x: 0, y: -50, width: 2, height: 10), .внеДисплея),
            (CGRect(x: -70, y: -40, width: 0, height: 5), .внеДисплея),
            (nil, .нетДоступа),
        ]
        let id = UUID(uuidString: "FCFA5DE8-2857-4155-918C-A0A717ACA43D")!
        for (рамка, ожидается) in случаи {
            let получено = try оператор.вычислить(рамка, дисплей: дисплей, пикселей: размер)
            precondition(получено == ожидается)
            if let адрес = получено.адрес(снимок: id) {
                let повтор = try JSONDecoder().decode(ОбластьДисплея.Адрес.self, from: JSONEncoder().encode(адрес))
                precondition(повтор == адрес && повтор.снимок == id)
            }
        }
        do {
            _ = try оператор.вычислить(дисплей, дисплей: дисплей, пикселей: .init(0, 150))
            preconditionFailure("Принята поверхность без пикселей")
        } catch ОбластьДисплея.Ошибка.геометрия {}

        let контекст = CGContext(data: nil, width: размер.x, height: размер.y, bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
        контекст.setFillColor(red: 0.5, green: 0.25, blue: 1, alpha: 1)
        контекст.fill(CGRect(x: 0, y: 0, width: размер.x, height: размер.y))
        let растр = try СнимокДисплея.упаковать(контекст.makeImage()!,
            запрос: .init(событие: id, времяНс: 1, дисплей: 37), область: дисплей)
        let каталог = URL(filePath: аргументы[2], directoryHint: .isDirectory)
        try растр.сохранить(в: Сегмент(кореньДанных: каталог, запись: true))
        let сегмент = try Сегмент(кореньДанных: каталог, запись: false, создать: false)
        let повторный = try СнимокДисплея.Растр.прочитать(id, из: сегмент)
        precondition(повторный.png == растр.png && повторный.областьДисплея == дисплей)
        let png = CGImageSourceCreateWithData(повторный.png as CFData, nil)!
        let изображение = CGImageSourceCreateImageAtIndex(png, 0, nil)!
        precondition(изображение.width == размер.x && изображение.height == размер.y)

        do {
            _ = try await СнимокДисплея.захватить(.init(событие: id, времяНс: 1, дисплей: .max))
            preconditionFailure("Захвачен несуществующий дисплей")
        } catch СнимокДисплея.Ошибка.нетДоступа {
            print("Захват: нет доступа")
        } catch СнимокДисплея.Ошибка.нетДисплея {
            print("Захват: дисплей не найден")
        }
        print("7 проекций, 4 адреса, отказ недопустимой геометрии, PNG совпал при чтении OBS1")
    }
}
