#if FUMA_MACOS
import AppKit

enum ВходСцены {
    case число(Double)
    case указатель(УказательСцены)

    var поля: [String: String] {
        switch self {
        case .число(let значение): ["значение": String(значение)]
        case .указатель(let точка): точка.поля
        }
    }

    var число: Double? {
        if case .число(let значение) = self { return значение }
        return nil
    }

    var указатель: УказательСцены? {
        if case .указатель(let точка) = self { return точка }
        return nil
    }
}

struct УказательСцены: Encodable {
    static let именаПолей: Set<String> = ["x", "y", "width", "height", "xFraction", "yFraction"]
    let x, y, width, height: Double

    // Начало в левом нижнем углу представления независимо от его isFlipped.
    @MainActor init?(_ событие: NSEvent, в вид: NSView) {
        guard let окно = вид.window, событие.window === окно, !вид.isHiddenOrHasHiddenAncestor,
              let корень = окно.contentView else { return nil }
        let положение = событие.locationInWindow
        let корневаяТочка = корень.superview?.convert(положение, from: nil) ?? положение
        guard let попадание = корень.hitTest(корневаяТочка), попадание === вид || попадание.isDescendant(of: вид)
        else { return nil }
        let точка = вид.convert(положение, from: nil)
        let область = вид.bounds
        guard область.contains(точка), область.width.isFinite, область.height.isFinite,
              область.width > 0, область.height > 0 else { return nil }
        x = Double(точка.x - область.minX)
        y = Double(вид.isFlipped ? область.maxY - точка.y : точка.y - область.minY)
        width = Double(область.width)
        height = Double(область.height)
    }

    var поля: [String: String] {
        ["x": String(x), "y": String(y), "width": String(width), "height": String(height),
         "xFraction": String(x / width), "yFraction": String(y / height)]
    }
}
#endif
