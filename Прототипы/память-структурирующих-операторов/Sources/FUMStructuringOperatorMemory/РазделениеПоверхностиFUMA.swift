public enum РазделениеПоверхностиFUMA: Sendable {
    case нет, рядом, другПодДругом, поРазмеру

    public static var штатное: Self {
        #if os(iOS) || os(Android)
        .другПодДругом
        #else
        .поРазмеру
        #endif
    }

    private func области(_ размер: SIMD2<Int>) -> (текст: SIMD2<Int>, холст: SIMD2<Int>) {
        guard self != .нет else { return (размер, .zero) }
        let ось = self == .другПодДругом || (self == .поРазмеру && размер.y > размер.x) ? 1 : 0
        var текст = размер
        var холст = SIMD2<Int>.zero
        текст[ось] = max(1, размер[ось] / 2)
        холст[ось] = текст[ось]
        return (текст, холст)
    }

    public func размерТекста(_ размер: SIMD2<Int>) -> SIMD2<Int> { области(размер).текст }
    public func началоХолста(_ размер: SIMD2<Int>) -> SIMD2<Int> { области(размер).холст }
}
