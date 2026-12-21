public enum РазделениеПоверхностиFUMA: Sendable {
    case нет, рядом, другПодДругом

    public static var штатное: Self {
        #if os(iOS) || os(Android)
        .другПодДругом
        #else
        .рядом
        #endif
    }

    public func размерТекста(_ размер: SIMD2<Int>) -> SIMD2<Int> {
        switch self {
        case .нет: размер
        case .рядом: .init(max(1, размер.x / 2), размер.y)
        case .другПодДругом: .init(размер.x, max(1, размер.y / 2))
        }
    }

    public func началоХолста(_ размер: SIMD2<Int>) -> SIMD2<Int> {
        let текст = размерТекста(размер)
        return switch self {
        case .нет: .zero
        case .рядом: .init(текст.x, 0)
        case .другПодДругом: .init(0, текст.y)
        }
    }
}
