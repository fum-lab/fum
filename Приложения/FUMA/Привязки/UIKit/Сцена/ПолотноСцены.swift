import UIKit

@MainActor
final class ПолотноСценыUIKit: UIView {
    struct Представление {
        let адрес: String
        let редакция: Int
        let текст: String
        let изображение: UIImage
        let подписьКнопки: String
        let цветКнопки: UIColor
    }

    private final class КнопкаДоступности: UIAccessibilityElement {
        var нажать: (() -> Bool)?

        override func accessibilityActivate() -> Bool { нажать?() ?? false }
    }

    private var сцена: Представление?
    private lazy var кнопка = КнопкаДоступности(accessibilityContainer: self)
    private let действие: (String, Int) -> Bool
    var передаватьКасанияUIKit = true

    init(действие: @escaping (String, Int) -> Bool) {
        self.действие = действие
        super.init(frame: .zero)
        isOpaque = true
        isMultipleTouchEnabled = false
        кнопка.accessibilityTraits = [.button]
        кнопка.нажать = { [weak self] in self?.передатьНажатие() ?? false }
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    func предъявить(_ сцена: Представление) {
        self.сцена = сцена
        accessibilityLabel = сцена.текст
        кнопка.accessibilityLabel = сцена.подписьКнопки
        accessibilityElements = [кнопка]
        setNeedsLayout()
        setNeedsDisplay()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        кнопка.accessibilityFrameInContainerSpace = рамкаКнопки
    }

    private var рамкаКнопки: CGRect {
        let x = ГеометрияКнопкиСцены.поШирине
        let y = ГеометрияКнопкиСцены.поВысоте
        return CGRect(x: bounds.minX + bounds.width * x.lowerBound,
            y: bounds.minY + bounds.height * y.lowerBound,
            width: bounds.width * (x.upperBound - x.lowerBound),
            height: bounds.height * (y.upperBound - y.lowerBound))
    }

    override func draw(_ rect: CGRect) {
        UIColor.systemBackground.setFill()
        UIRectFill(bounds)
        guard let сцена else { return }
        let слой = ГеометрияКнопкиСцены.слойПоВысоте
        сцена.изображение.draw(in: CGRect(x: bounds.minX,
            y: bounds.minY + bounds.height * слой.lowerBound,
            width: bounds.width, height: bounds.height * (слой.upperBound - слой.lowerBound)))
        сцена.цветКнопки.setFill()
        let рамка = рамкаКнопки
        UIRectFill(рамка)
        (сцена.подписьКнопки as NSString).draw(in: рамка.insetBy(dx: 8, dy: 8),
            withAttributes: [.font: UIFont.preferredFont(forTextStyle: .body), .foregroundColor: UIColor.label])
        (сцена.текст as NSString).draw(at: CGPoint(x: bounds.minX + 8, y: bounds.minY + 8),
            withAttributes: [.font: UIFont.preferredFont(forTextStyle: .body), .foregroundColor: UIColor.label])
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard передаватьКасанияUIKit, touches.count == 1, let touch = touches.first, передатьКасание(touch.location(in: self))
        else { super.touchesEnded(touches, with: event); return }
    }

    @discardableResult
    func передатьКасание(_ точка: CGPoint) -> Bool {
        guard bounds.width > 0, bounds.height > 0,
              ГеометрияКнопкиСцены.содержит(x: (точка.x - bounds.minX) / bounds.width,
                                         y: (точка.y - bounds.minY) / bounds.height)
        else { return false }
        return передатьНажатие()
    }

    private func передатьНажатие() -> Bool {
        guard let сцена, window != nil, !isHidden, alpha > 0 else { return false }
        return действие(сцена.адрес, сцена.редакция)
    }
}
