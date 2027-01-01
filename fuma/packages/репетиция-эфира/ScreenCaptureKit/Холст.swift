import AppKit

extension АрхивРепетиции {
    @MainActor
    public func показать(_ пакет: Пакет, на холсте: NSImageView) throws {
        try показать(пакет, на: холсте, пауза: false)
    }

    @MainActor
    func показать(_ пакет: Пакет, на холсте: NSImageView, пауза: Bool) throws {
        let байты = пауза ? Data(count: пакет.кадр.count) : пакет.кадр
        try Self.показатьBGRA(байты, ширина: ширина, высота: высота, на: холсте)
    }

    @MainActor
    static func показатьBGRA(_ байты: Data, ширина: Int, высота: Int, на холсте: NSImageView) throws {
        guard ширина > 0, высота > 0, ширина <= байты.count / 4 / высота,
              ширина * высота * 4 == байты.count,
              let источник = CGDataProvider(data: байты as CFData),
              let цвет = CGColorSpace(name: CGColorSpace.sRGB),
              let кадр = CGImage(width: ширина, height: высота, bitsPerComponent: 8,
                                 bitsPerPixel: 32, bytesPerRow: ширина * 4, space: цвет,
                                 bitmapInfo: [.byteOrder32Little, CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipFirst.rawValue)],
                                 provider: источник, decode: nil, shouldInterpolate: false, intent: .defaultIntent)
        else {
            холсте.image = nil
            throw CocoaError(.coderInvalidValue)
        }
        холсте.image = NSImage(cgImage: кадр, size: NSSize(width: ширина, height: высота))
    }
}
