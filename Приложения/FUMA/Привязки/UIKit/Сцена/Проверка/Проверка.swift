import SwiftUI
import UIKit

@main
enum ЗапускПроверкиUIKit {
    @MainActor static func main() {
#if FUMA_SCENE_ARCHIVE
        let аргументы = CommandLine.arguments
        if аргументы.count == 3, аргументы[1] == "--автономный-повтор", аргументы[2].hasPrefix("/") {
            do {
                try АрхивВычисленияFUMA.проверить(.автономно,
                    в: URL(filePath: аргументы[2], directoryHint: .isDirectory))
            } catch {
                FileHandle.standardError.write(Data("Автономный повтор: \(error)\n".utf8))
                exit(2)
            }
            return
        }
#endif
        UIApplicationMain(CommandLine.argc, CommandLine.unsafeArgv, nil, NSStringFromClass(ПроверкаUIKit.self))
    }
}

final class ПроверкаUIKit: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: nil, sessionRole: session.role)
        config.delegateClass = ПроверкаСцены.self
        return config
    }
}

final class ПроверкаСцены: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let сценаОкна = scene as? UIWindowScene else { preconditionFailure("Нет UIWindowScene") }
#if FUMA_SCENE_ARCHIVE
        if let строка = ProcessInfo.processInfo.environment["FUMA_SCENE_RUNTIME_ARCHIVE"],
           let режим = АрхивВычисленияFUMA.Режим(rawValue: строка) {
            do {
                try АрхивВычисленияFUMA.проверить(режим, в: .documentsDirectory)
            } catch {
                try? Data(String(describing: error).utf8).write(
                    to: URL.documentsDirectory.appending(path: "runtime-archive-error.txt"), options: .atomic)
            }
            return
        }
#endif
        let окно = UIWindow(windowScene: сценаОкна)
        let изображение = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { контекст in
            UIColor.blue.setFill()
            контекст.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        guard let граф = Bundle.main.url(forResource: "переход-сцены", withExtension: "json"),
              let данные = try? Data(contentsOf: граф),
              let сеанс = try? СеансСценыUIKit(граф: данные, адрес: "signal", текст: "Сцена",
                  изображение: изображение, подписьКнопки: "Сигнал")
        else { preconditionFailure("Не удалось открыть граф сцены") }
        let полотно = сеанс.полотно
        полотно.frame = CGRect(x: 0, y: 0, width: 400, height: 800)
        precondition((try? сеанс.нажать(адрес: "signal", редакцияНажатия: 0)) == false)
#if os(visionOS)
        let пространственная = ПространственноеПолотноСцены(полотно: полотно) { точка, принято in
            let файл = URL.documentsDirectory.appending(path: "gesture.json")
            let запись = [Double(точка.x), Double(точка.y), принято ? 1 : 0]
            try! JSONEncoder().encode(запись).write(to: файл, options: .atomic)
        }
        let контроллер = UIHostingController(rootView: пространственная)
        let нажать = пространственная.передатьПространственноеНажатие
#else
        let контроллер = UIViewController()
        контроллер.view = полотно
        let нажать = полотно.передатьКасание
#endif
        окно.rootViewController = контроллер
        window = окно
        окно.makeKeyAndVisible()
        контроллер.view.layoutIfNeeded()
        Task { @MainActor in
            await self.проверить(сеанс, нажать: нажать)
        }
    }

    private func проверить(_ сеанс: СеансСценыUIKit, нажать: (CGPoint) -> Bool) async {
        let полотно = сеанс.полотно
        полотно.layoutIfNeeded()
        let центр = CGPoint(x: полотно.bounds.midX, y: полотно.bounds.height * 0.75)
        let точкаЦвета = CGPoint(x: полотно.bounds.width * 0.65, y: полотно.bounds.height * 0.82)
        let до = кадр(полотно)
        if ProcessInfo.processInfo.environment["FUMA_SCENE_EXTERNAL_CLICK"] == "1" {
            let готовность = URL.documentsDirectory.appending(path: "ready")
            try! Data().write(to: готовность, options: .atomic)
            let предел = ContinuousClock.now.advanced(by: .seconds(85))
            while сеанс.редакция == 0 && ContinuousClock.now < предел {
                try? await Task.sleep(for: .milliseconds(50))
            }
            try? await Task.sleep(for: .milliseconds(500))
        } else {
            precondition(нажать(центр))
        }
        precondition(сеанс.редакция == 1)
        let после = кадр(полотно)
        if ProcessInfo.processInfo.environment["FUMA_SCENE_RUNTIME_METAL"] == "1" {
            do {
                let профиль = try ПрофильВычисленияFUMA.проверить(до: 0, после: сеанс.редакция)
                try JSONEncoder().encode(профиль).write(to: URL.documentsDirectory.appending(path: "runtime-metal.json"),
                    options: .atomic)
            } catch {
                try? Data(String(describing: error).utf8).write(
                    to: URL.documentsDirectory.appending(path: "runtime-metal-error.txt"), options: .atomic)
                return
            }
        }
        let ширина = Int(полотно.bounds.width.rounded(.up))
        let высота = Int(полотно.bounds.height.rounded(.up))
        let границы = границыИзменений(до: до, после: после, ширина: ширина, высота: высота)
        let ожидаемыеГраницы = [
            Int(floor(полотно.bounds.width * 0.25)),
            Int(floor(полотно.bounds.height * 0.625)),
            Int(ceil(полотно.bounds.width * 0.75)),
            Int(ceil(полотно.bounds.height * 0.875))
        ]
        precondition(границы == ожидаемыеГраницы, "Изменения кадра вышли за ожидаемые границы кнопки")
        let начало = (Int(точкаЦвета.y) * ширина + Int(точкаЦвета.x)) * 4
        let цветДо = Array(до[начало..<начало + 4])
        let цветПосле = Array(после[начало..<начало + 4])
        precondition(цветДо == [16, 48, 96, 255] && цветПосле == [16, 144, 64, 255])
        precondition((try? сеанс.нажать(адрес: "signal", редакцияНажатия: 0)) == false)
        precondition(!нажать(.zero))
        guard let кнопка = полотно.accessibilityElements?.first as? UIAccessibilityElement else {
            preconditionFailure("Нет кнопки доступности")
        }
        precondition(кнопка.accessibilityLabel == "Сигнал" && кнопка.accessibilityTraits.contains(.button))
        precondition(кнопка.accessibilityFrameInContainerSpace.contains(центр) && кнопка.accessibilityActivate())
        precondition(сеанс.редакция == 2)
        let отчёт = URL.documentsDirectory.appending(path: "result.json")
        try! Data(до).write(to: URL.documentsDirectory.appending(path: "до.rgba"))
        try! Data(после).write(to: URL.documentsDirectory.appending(path: "после.rgba"))
        let кодировщик = JSONEncoder()
        кодировщик.outputFormatting = [.sortedKeys]
        try! кодировщик.encode(["редакция": [сеанс.редакция], "размер": [ширина, высота], "доRGBA": цветДо.map(Int.init),
                               "послеRGBA": цветПосле.map(Int.init), "границыИзменений": границы]).write(to: отчёт, options: .atomic)
    }

    private func границыИзменений(до: [UInt8], после: [UInt8], ширина: Int, высота: Int) -> [Int] {
        var слева = ширина
        var сверху = высота
        var справа = 0
        var снизу = 0
        for y in 0..<высота {
            for x in 0..<ширина {
                let начало = 4 * (y * ширина + x)
                let пиксель = начало..<начало + 4
                guard !до[пиксель].elementsEqual(после[пиксель]) else { continue }
                слева = min(слева, x)
                сверху = min(сверху, y)
                справа = max(справа, x + 1)
                снизу = max(снизу, y + 1)
            }
        }
        return [слева, сверху, справа, снизу]
    }

    private func кадр(_ полотно: ПолотноСценыUIKit) -> [UInt8] {
        let ширина = Int(полотно.bounds.width.rounded(.up))
        let высота = Int(полотно.bounds.height.rounded(.up))
        let размер = CGSize(width: ширина, height: высота)
        let формат = UIGraphicsImageRendererFormat()
        формат.scale = 1
        формат.opaque = true
        формат.preferredRange = .standard
        let изображение = UIGraphicsImageRenderer(size: размер, format: формат).image { _ in
            полотно.draw(полотно.bounds)
        }
        var rgba = [UInt8](repeating: 0, count: ширина * высота * 4)
        rgba.withUnsafeMutableBytes { байты in
            guard let cg = изображение.cgImage, let пространство = CGColorSpace(name: CGColorSpace.sRGB),
                  let проба = CGContext(data: байты.baseAddress, width: ширина, height: высота, bitsPerComponent: 8,
                    bytesPerRow: ширина * 4, space: пространство,
                    bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue)
            else { preconditionFailure("Не удалось прочитать кадр UIKit") }
            проба.draw(cg, in: CGRect(origin: .zero, size: размер))
        }
        return rgba
    }
}
