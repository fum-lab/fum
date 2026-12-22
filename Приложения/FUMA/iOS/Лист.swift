import UIKit

@main
final class Приложение: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let конфигурация = UISceneConfiguration(name: nil, sessionRole: session.role)
        конфигурация.delegateClass = Сцена.self
        return конфигурация
    }
}

final class Сцена: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options: UIScene.ConnectionOptions) {
        guard let сцена = scene as? UIWindowScene else { return }
        let окно = UIWindow(windowScene: сцена)
        let контроллер = UIViewController()
        контроллер.view = Экран()
        окно.rootViewController = контроллер
        window = окно
        окно.makeKeyAndVisible()
    }
}

final class Экран: UIView {
    private var состояние = SheetView()
    private var размер = CGSize.zero
    private var начало: CGPoint?
    private let кадр = CALayer()
    private var мигание: Task<Void, Never>?

    override func layoutSubviews() {
        super.layoutSubviews()
        let область = bounds.inset(by: safeAreaInsets)
        if кадр.superlayer == nil {
            backgroundColor = .white
            layer.addSublayer(кадр)
            состояние.gesture = fum_sheet_start(0, 3)
        }
        кадр.frame = область
        if размер != область.size {
            размер = область.size
            показать(.zero)
        }
    }

    private func получить(_ сдвиг: CGPoint) -> CGImage? {
        let w = Int(размер.width), h = Int(размер.height)
        guard (2...2048).contains(w), (2...2048).contains(h) else { return nil }
        var данные = Data(count: w*h*3)
        let успех = данные.withUnsafeMutableBytes { (байты: UnsafeMutableRawBufferPointer) in
            fum_frame(&состояние, UInt32(w), UInt32(h), Int32(сдвиг.x), Int32(сдвиг.y),
                      байты.bindMemory(to: UInt8.self).baseAddress)
        }
        guard успех != 0, let источник = CGDataProvider(data: данные as CFData),
              let изображение = CGImage(width: w, height: h, bitsPerComponent: 8, bitsPerPixel: 24,
                  bytesPerRow: w*3, space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: [],
                  provider: источник, decode: nil, shouldInterpolate: true, intent: .defaultIntent)
        else { return nil }
        return изображение
    }

    private func вывести(_ изображение: CGImage) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        кадр.contents = изображение
        CATransaction.commit()
    }

    private func показать(_ событие: CGPoint) {
        мигание?.cancel()
        guard let основной = получить(событие) else { return }
        вывести(основной)
        мигание = Task { [weak self] in
            do {
                try await Task.sleep(for: .milliseconds(500))
                guard let второй = self?.получить(CGPoint(x: 34816, y: 34816)) else { return }
                while let экран = self, let сцена = экран.window?.windowScene {
                    if сцена.activationState == .foregroundActive { экран.вывести(второй) }
                    try await Task.sleep(for: .milliseconds(500))
                    экран.вывести(основной)
                    try await Task.sleep(for: .milliseconds(500))
                }
            } catch { return }
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { мигание?.cancel(); размер = .zero }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        начало = touches.first?.location(in: self)
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        начало = nil
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        defer { начало = nil }
        guard let начало, let конец = touches.first?.location(in: self) else { return }
        let сдвиг = CGPoint(x: конец.x - начало.x, y: конец.y - начало.y)
        if abs(сдвиг.x) < 3 && abs(сдвиг.y) < 3 {
            guard кадр.frame.contains(начало), кадр.frame.contains(конец) else { return }
            показать(CGPoint(x: 32768 + конец.x - кадр.frame.minX,
                            y: 32768 + конец.y - кадр.frame.minY))
        } else {
            показать(сдвиг)
        }
    }
}
