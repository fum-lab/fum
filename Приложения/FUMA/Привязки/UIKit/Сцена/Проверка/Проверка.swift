import SwiftUI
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
        let пространственная = ПространственноеПолотноСцены(полотно: полотно)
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
        DispatchQueue.main.async {
            self.проверить(сеанс, нажать: нажать)
        }
    }

    private func проверить(_ сеанс: СеансСценыUIKit, нажать: (CGPoint) -> Bool) {
        let полотно = сеанс.полотно
        полотно.layoutIfNeeded()
        let центр = CGPoint(x: полотно.bounds.midX, y: полотно.bounds.height * 0.75)
        precondition(нажать(центр))
        precondition(сеанс.редакция == 1)
        precondition((try? сеанс.нажать(адрес: "signal", редакцияНажатия: 0)) == false)
        precondition(!нажать(.zero))
        guard let кнопка = полотно.accessibilityElements?.first as? UIAccessibilityElement else {
            preconditionFailure("Нет кнопки доступности")
        }
        precondition(кнопка.accessibilityLabel == "Сигнал" && кнопка.accessibilityTraits.contains(.button))
        precondition(кнопка.accessibilityFrameInContainerSpace.contains(центр) && кнопка.accessibilityActivate())
        precondition(сеанс.редакция == 2)
        let отчёт = URL.documentsDirectory.appending(path: "result.json")
        try! JSONEncoder().encode(["редакция": сеанс.редакция]).write(to: отчёт)
    }
}
