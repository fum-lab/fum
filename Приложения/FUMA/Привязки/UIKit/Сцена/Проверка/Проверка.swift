import UIKit

@main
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
        let окно = UIWindow(windowScene: сценаОкна)
        let контроллер = UIViewController()
        var события: [String] = []
        let полотно = ПолотноСценыUIKit { адрес, редакция in
            события.append("\(адрес):\(редакция)")
            return true
        }
        let изображение = UIGraphicsImageRenderer(size: CGSize(width: 8, height: 8)).image { контекст in
            UIColor.blue.setFill()
            контекст.fill(CGRect(x: 0, y: 0, width: 8, height: 8))
        }
        полотно.frame = CGRect(x: 0, y: 0, width: 400, height: 800)
        полотно.предъявить(.init(адрес: "signal", редакция: 7, текст: "Сцена",
            изображение: изображение, подписьКнопки: "Сигнал", цветКнопки: .systemOrange))
        precondition(!полотно.передатьКасание(CGPoint(x: 200, y: 600)))
        контроллер.view = полотно
        окно.rootViewController = контроллер
        window = окно
        окно.makeKeyAndVisible()
        полотно.layoutIfNeeded()
        let центр = CGPoint(x: полотно.bounds.midX, y: полотно.bounds.height * 0.75)
        precondition(полотно.передатьКасание(центр))
        precondition(!полотно.передатьКасание(CGPoint(x: 0, y: 0)))
        guard let кнопка = полотно.accessibilityElements?.first as? UIAccessibilityElement else {
            preconditionFailure("Нет кнопки доступности")
        }
        precondition(кнопка.accessibilityLabel == "Сигнал" && кнопка.accessibilityTraits.contains(.button))
        precondition(кнопка.accessibilityFrameInContainerSpace.contains(центр) && кнопка.accessibilityActivate())
        precondition(события == ["signal:7", "signal:7"])
        let отчёт = URL.documentsDirectory.appending(path: "result.json")
        try! JSONEncoder().encode(события).write(to: отчёт)
    }
}
