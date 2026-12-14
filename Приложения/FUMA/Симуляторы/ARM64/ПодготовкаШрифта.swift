import CoreGraphics
import CoreText
import Foundation

private enum AtlasError: Error {
    case usage
    case font
    case context
}

@main
struct SheetFontAtlas {
    static func main() throws {
        let arguments = CommandLine.arguments
        guard arguments.count == 3 else { throw AtlasError.usage }
        guard let provider = CGDataProvider(url: URL(fileURLWithPath: arguments[1]) as CFURL),
              let graphicsFont = CGFont(provider) else { throw AtlasError.font }
        #if FUMA_MEDIA_EDITOR
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 30, nil, nil)
        #else
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 12, nil, nil)
        #endif
        let characters = Array(0x20...0x7e) + Array(0x400...0x45f)
        var atlas = Data()
        for code in characters {
            var character = UniChar(code)
            var glyph: CGGlyph = 0
            let found = CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
            if !found {
                character = 0x3f
                guard CTFontGetGlyphsForCharacters(font, &character, &glyph, 1) else { throw AtlasError.font }
            }
            atlas.append(contentsOf: try raster(glyph, font: font))
        }
        try atlas.write(to: URL(fileURLWithPath: arguments[2]))
    }

    private static func raster(_ glyph: CGGlyph, font: CTFont) throws -> [UInt8] {
        #if FUMA_MEDIA_EDITOR
        let width = 20
        let height = 40
        #else
        let width = 8
        let height = 16
        #endif
        var pixels = [UInt8](repeating: 0, count: width * height)
        return try pixels.withUnsafeMutableBytes { pixels in
            guard let context = CGContext(data: pixels.baseAddress, width: width, height: height,
                                          bitsPerComponent: 8, bytesPerRow: width,
                                          space: CGColorSpaceCreateDeviceGray(), bitmapInfo: 0),
                  let data = pixels.bindMemory(to: UInt8.self).baseAddress else { throw AtlasError.context }
            if let path = CTFontCreatePathForGlyph(font, glyph, nil) {
                let box = path.boundingBoxOfPath
                if !box.isEmpty {
                    #if FUMA_MEDIA_EDITOR
                    let scale = min(1, 18 / box.width)
                    context.translateBy(x: 10 - box.midX * scale, y: 10)
                    #else
                    let scale = min(1, 7 / box.width)
                    context.translateBy(x: 0.5 - box.minX * scale, y: 4)
                    #endif
                    context.scaleBy(x: scale, y: 1)
                    context.setFillColor(gray: 1, alpha: 1)
                    context.addPath(path)
                    context.fillPath()
                }
            }
            #if FUMA_MEDIA_EDITOR
            return Array(UnsafeBufferPointer(start: data, count: width * height))
            #else
            return (0..<height).map { row in
                (0..<width).reduce(UInt8(0)) { mask, column in
                    data[row * width + column] >= 96 ? mask | (0x80 >> column) : mask
                }
            }
            #endif
        }
    }
}
