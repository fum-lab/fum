import AppKit
import SwiftUI
import FUMStructuringOperatorMemory
import Foundation
import CoreGraphics
import ImageIO
import КонтейнерНаблюдений

@main
struct Сверить {
    @MainActor static func main() async throws {
        let аргументы = CommandLine.arguments
        let определение = try Data(contentsOf: URL(filePath: аргументы[1]))
        let оператор = try ОбластьДисплея(определение: определение)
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
        контекст.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        контекст.fill(CGRect(x: 0, y: 0, width: размер.x, height: размер.y))
        контекст.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        контекст.fill(CGRect(x: 0, y: 120, width: 20, height: 30))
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

        let ax = Data(#"""
        {"schema":"fum.ax-snapshot.1","timestamp":"2026-01-01T00:00:00Z","status":"ok",
         "displays":[{"id":37,"x":-100,"y":-50,"width":100,"height":50,"pixelWidth":200,"pixelHeight":150}],
         "applications":[
           {"pid":11,"windowsReadable":true,"windows":[
             {"title":"fixture-private-title","frame":{"x":-110,"y":-55,"width":20,"height":15}},
             {"frame":null},{"frame":{"x":10,"y":10,"width":20,"height":20}}]},
           {"pid":12,"windowsReadable":false,"windows":[]},
           {"pid":13,"windowsReadable":true,"windows":[]}
         ]}
        """#.utf8)
        let снимок = try СнимокОбластейВнимания(растр: растр, показанияAX: ax, определение: определение)
        precondition(снимок.окна.map(\.состояние) == [.область, .рамкаНедоступна, .внеДисплея, .окнаНедоступны])
        let комплект = каталог.appending(path: id.uuidString, directoryHint: .isDirectory)
        try FileManager.default.createDirectory(at: комплект, withIntermediateDirectories: false)
        let окно = СценаДляУвеличения.Окно(pid: 11, номер: 0)
        do {
            let писатель = try Сегмент(кореньДанных: комплект, запись: true)
            let сцена = СнимокСлояСцены(схема: "fum.снимок-кадра-сцены.1", цвет: [0, 0, 1],
                                       кнопка: .init(адрес: "signal", подпись: "Сигнал"))
            let шейдер = try ОпределениеОператора.разобрать(Data(contentsOf: URL(filePath: аргументы[3])))
            let растрТекста = try РастрMetal(программа: шейдер, сетка: 4)
            var контурТекста = РастрMetal.Сцена()
            try контурТекста.добавить([[0, 4, 50], [1, 12, 50], [1, 12, 58], [1, 4, 58], [3]],
                                     масштаб: 1, x: 0, y: 0)
            let кадрТекста = try растрТекста.кадр(контурТекста, ширина: 23, высота: 33)
            let проекцияТекста = ГеометрияПредъявленияFUMA.вписать(исходник: .init(23, 33), текстура: .init(23, 33))!
            let контуры = кадрТекста.источникКонтуров?.снимок(проекцияТекста)
            precondition(контуры?.контуры.first?.count == 8)
            let маскаMetal = try кадрТекста.прочитатьМаску()
            precondition(маскаMetal[5 * 23 + 3] == 255)
            let геометрия = ГеометрияПредъявленнойСцены(pid: 11, запрос: растр.запрос, кадр: 9, ширина: 23, высота: 33,
                рамка: CGRect(x: -100, y: -50, width: 11.5, height: 11), редакция: 1, сцена: сцена, текст: контуры)
            let данные = try PropertyListEncoder().encode(геометрия)
            let прочитанная = try PropertyListDecoder().decode(ГеометрияПредъявленнойСцены.self, from: данные)
            let связанный = try снимок.связатьДоступнуюГеометрию(прочитанная)
            precondition(связанный.номерКадраСцены == 9)
            try связанный.сохранить(в: писатель)
            let отказAX = Data(#"{"schema":"fum.ax-snapshot.1","timestamp":"2026-01-01T00:00:00Z","status":"waiting_for_accessibility_permission","applications":[]}"#.utf8)
            let снимокБезAX = try СнимокОбластейВнимания(растр: растр, показанияAX: отказAX, определение: определение)
                .связатьДоступнуюГеометрию(прочитанная)
            precondition(снимокБезAX.окна.isEmpty && снимокБезAX.номерКадраСцены == nil &&
                         снимокБезAX.статусAX == "waiting_for_accessibility_permission")
            let подмена = ГеометрияПредъявленнойСцены(pid: 11, запрос: растр.запрос, кадр: 9, ширина: 24, высота: 33,
                рамка: геометрия.рамка, редакция: 1, сцена: сцена)
            do {
                _ = try снимок.связатьГеометрию(подмена, номерОкна: 0)
                preconditionFailure("Принята подмена ширины предъявленного кадра")
            } catch СнимокОбластейВнимания.Ошибка.неверныйАдрес {}
            let чужоеСобытие = ГеометрияПредъявленнойСцены(pid: 11,
                запрос: .init(событие: UUID(), времяНс: растр.запрос.времяНс, дисплей: 37),
                кадр: 9, ширина: 23, высота: 33, рамка: геометрия.рамка, редакция: 1, сцена: сцена)
            do {
                _ = try снимок.связатьГеометрию(чужоеСобытие, номерОкна: 0)
                preconditionFailure("Принята геометрия иного события на том же дисплее")
            } catch СнимокОбластейВнимания.Ошибка.неверныйАдрес {}
        }
        let читатель = try Сегмент(кореньДанных: комплект, запись: false, создать: false)
        let сырьё = try читатель.извлечь(id.uuidString)
        precondition(сырьё.range(of: Data("fixture-private-title".utf8)) == nil)
        let возобновлённый = try СнимокОбластейВнимания.повторить(id, из: читатель)
        precondition(возобновлённый.окна == снимок.окна && возобновлённый.номерКадраСцены == 9)
        let квитанция = try возобновлённый.квитанцияПовтора(из: читатель)
        precondition(квитанция.событие == id && квитанция.ширина == 200 && квитанция.высота == 150)
        precondition(квитанция.областей == 1 && квитанция.внеДисплея == 1 &&
                     квитанция.рамокНедоступно == 1 && квитанция.списковНедоступно == 1)
        precondition(квитанция.кадрСцены == 9 && квитанция.ширинаПробногоУвеличения == 80 &&
                     квитанция.высотаПробногоУвеличения == 120)
        let JSON = try JSONEncoder().encode(квитанция)
        precondition(JSON.range(of: Data("fixture-private-title".utf8)) == nil)
        print("Квитанция повтора проверена: \(комплект.path)")
        let адрес = возобновлённый.окна[0].адрес!
        let исходный = try возобновлённый.увеличитьОбластьСцены(адрес, окно: окно, из: читатель, масштаб: 1)
        let границы = try возобновлённый.границыУвеличения(окно: окно, из: читатель)
        precondition(границы == адрес)
        let навигация = НавигацияСнимка(CGSize(width: 400, height: 400), ширина: 200, высота: 150)!
        precondition(навигация.рамка == CGRect(x: 0, y: 50, width: 400, height: 300))
        precondition(навигация.показать(границы.область) == CGRect(x: 0, y: 50, width: 40, height: 60))
        let выбраннаяОбласть = навигация.выбрать(от: CGPoint(x: 11, y: 97), до: CGPoint(x: 50, y: 120),
                                                 в: границы.область)
        precondition(выбраннаяОбласть == .init(слева: 5, сверху: 23, справа: 20, снизу: 30))
        precondition(навигация.выбрать(от: CGPoint(x: 11, y: 10), до: CGPoint(x: 50, y: 100),
                                       в: границы.область) == nil)
        let просмотр = try ВыборОбластиВнимания(снимок: возобновлённый, сегмент: читатель)
        просмотр.выбор = 0
        precondition(просмотр.увеличение?.width == 80)
        просмотр.перетащить(навигация, от: CGPoint(x: 11, y: 97), до: CGPoint(x: 50, y: 120))
        precondition(просмотр.фрагмент?.область == выбраннаяОбласть && просмотр.увеличение?.width == 60 &&
                     просмотр.увеличение?.height == 28)
        просмотр.перетащить(навигация, от: CGPoint(x: 11, y: 10), до: CGPoint(x: 50, y: 100))
        precondition(просмотр.фрагмент?.область == выбраннаяОбласть)
        _ = NSApplication.shared
        let представление = NSHostingView(rootView: ПросмотрОбластейВнимания(состояние: просмотр))
        представление.frame = CGRect(x: 0, y: 0, width: 900, height: 610)
        представление.layoutSubtreeIfNeeded()
        precondition(представление.fittingSize.width >= 570 && представление.fittingSize.height >= 230)
        просмотр.выбор = 1
        precondition(просмотр.увеличение == nil && просмотр.фрагмент == nil)
        print("Просмотр OBS1: AppKit разложил представление, модель выбора обновила и очистила фрагмент")
        let увеличенный = try возобновлённый.увеличитьОбластьСцены(адрес, окно: окно, из: читатель, масштаб: 4)
        precondition(увеличенный.ширина == 80 && увеличенный.высота == 120)
        func пиксель(_ растр: СценаДляУвеличения.Рендер, x: Int, y: Int) -> [UInt8] {
            let начало = (y * растр.ширина + x) * 4
            return Array(растр.bgra[начало..<(начало + 4)])
        }
        precondition(пиксель(исходный, x: 3, y: 5) == [0, 0, 0, 255])
        precondition(пиксель(увеличенный, x: 12, y: 20) == [0, 0, 0, 255])
        precondition(пиксель(увеличенный, x: 12, y: 36) == [255, 255, 255, 255])
        print("Контуры текста: подтверждены размеры, ориентация и цвет при 1× и 4×")
        precondition(пиксель(исходный, x: 5, y: 23) == [255, 0, 0, 255])
        precondition(пиксель(увеличенный, x: 23, y: 92) == [64, 144, 16, 255])
        precondition(пиксель(увеличенный, x: 0, y: 0) == [255, 255, 255, 255])
        do {
            _ = try возобновлённый.увеличитьОбластьСцены(адрес, окно: окно, из: читатель, масштаб: 9)
            preconditionFailure("Принят масштаб за пределами контракта")
        } catch СценаДляУвеличения.Ошибка.размер {}
        let подОбласть = ОбластьДисплея.Адрес(снимок: id,
            область: .init(слева: 5, сверху: 23, справа: 6, снизу: 24))
        let выбранный = try возобновлённый.увеличитьОбластьСцены(подОбласть, окно: окно,
                                                                из: читатель, масштаб: 4)
        precondition(выбранный.ширина == 4 && выбранный.высота == 4)
        precondition(пиксель(выбранный, x: 3, y: 0) == пиксель(увеличенный, x: 23, y: 92))
        let внеОкна = ОбластьДисплея.Адрес(снимок: id,
            область: .init(слева: 20, сверху: 23, справа: 21, снизу: 24))
        for (кандидат, владелец) in [(внеОкна, окно), (подОбласть, .init(pid: 12, номер: 0))] {
            do {
                _ = try возобновлённый.увеличитьОбластьСцены(кандидат, окно: владелец, из: читатель, масштаб: 4)
                preconditionFailure("Принята область за пределами окна или чужое окно")
            } catch СнимокОбластейВнимания.Ошибка.неверныйАдрес {}
        }
        let участок = try возобновлённый.прочитатьОбласть(адрес)
        precondition(участок.width == 20 && участок.height == 30)
        let образец = CGContext(data: nil, width: 1, height: 1, bitsPerComponent: 8,
            bytesPerRow: 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue)!
        образец.draw(участок, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        precondition(Array(UnsafeRawBufferPointer(start: образец.data!, count: 3)) == [255, 0, 0])
        let неверныйAX = String(decoding: ax, as: UTF8.self).replacingOccurrences(of: "\"pixelWidth\":200", with: "\"pixelWidth\":201")
        do {
            _ = try СнимокОбластейВнимания(растр: растр, показанияAX: Data(неверныйAX.utf8), определение: определение)
            preconditionFailure("Принята несовместимая геометрия дисплея")
        } catch СнимокОбластейВнимания.Ошибка.несовпадениеДисплея {}

        do {
            _ = try await СнимокДисплея.захватить(.init(событие: id, времяНс: 1, дисплей: .max))
            preconditionFailure("Захвачен несуществующий дисплей")
        } catch СнимокДисплея.Ошибка.нетДоступа {
            print("Захват: нет доступа")
        } catch СнимокДисплея.Ошибка.нетДисплея {
            print("Захват: дисплей не найден")
        }
        print("Сцена: повтор из OBS1, 4×, подвыборка, отказы чужого окна и выхода за границы")
        print("7 проекций, 4 адреса, отказ недопустимой геометрии, PNG совпал при чтении OBS1")
        print("Снимок AX: 4 состояния окон, верхняя область 20×30, повтор и отказ подмены размера")
    }
}
