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
        guard arguments.count == 3 || arguments.count == 4 else { throw AtlasError.usage }
        if arguments.count == 4 && ["--сверить", "--порции", "--строка"].contains(arguments[1]) {
            struct Metric: Decodable { let ширина: Int; let номер: Int; let пШ: Int; let пВ: Int }
            struct Input: Decodable { let номера: [Int]; let байты: [UInt8] }
            let decoder = JSONDecoder()
            let url = URL(fileURLWithPath: arguments[3])
            let input = try decoder.decode(Input.self, from: Data(contentsOf: url))
            let rows = try decoder.decode([Metric].self, from: Data(contentsOf: URL(fileURLWithPath: arguments[2])))
            let widths = try decoder.decode([Int].self, from: Data(contentsOf: url.appendingPathExtension("widths")))
            guard rows.count == 191, rows.map(\.номер) == input.номера,
                  rows.map(\.ширина) == widths, widths[0x69 - 0x20] < widths[0x57 - 0x20] else {
                FileHandle.standardError.write(Data("Расхождение метрик FUMA и CoreText\n".utf8))
                exit(1)
            }
            if arguments[1] == "--строка" {
                // Проверочная строка в порядке ASCII-части атласа Canada1500.
                let advances = "Privet, FUMA!".utf8.map { rows[Int($0) - 0x20].ширина }
                let request: [String: Any] = ["продвижения": advances, "единицНаEm": 1000,
                    "размер": 30, "х": 180, "база": 70, "начало": advances.count, "конец": advances.count]
                FileHandle.standardOutput.write(try JSONSerialization.data(withJSONObject: request, options: .sortedKeys))
            }
            if arguments[1] == "--порции" {
                guard input.байты.count >= 2 else { throw AtlasError.font }
                for start in stride(from: 0, to: rows.count, by: 8) {
                    let chunk = rows[start..<min(start + 8, rows.count)]
                    var bytes = [UInt8]()
                    for row in chunk {
                        for offset in [row.пШ, row.пВ] {
                            guard offset >= 0, offset < input.байты.count - 1 else { throw AtlasError.font }
                            bytes += input.байты[offset...offset + 1]
                        }
                    }
                    let payload: [String: Any] = ["число": chunk.count, "полных": chunk.count,
                        "номера": Array(0..<chunk.count), "байты": bytes]
                    let data = try JSONSerialization.data(withJSONObject: payload, options: .sortedKeys)
                    print(String(decoding: data, as: UTF8.self))
                }
            }
            return
        }
        guard let provider = CGDataProvider(url: URL(fileURLWithPath: arguments[1]) as CFURL),
              let graphicsFont = CGFont(provider) else { throw AtlasError.font }
        #if FUMA_MEDIA_EDITOR
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 30, nil, nil)
        #else
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 12, nil, nil)
        #endif
        let characters = Array(0x20...0x7e) + Array(0x400...0x45f)
        var atlas = Data()
        var ids = [Int]()
        var widths = [Int]()
        let units = CTFontGetUnitsPerEm(font)
        let reference = CTFontCreateWithGraphicsFont(graphicsFont, CGFloat(units), nil, nil)
        for code in characters {
            var character = UniChar(code)
            var glyph: CGGlyph = 0
            let found = CTFontGetGlyphsForCharacters(font, &character, &glyph, 1)
            if !found {
                character = 0x3f
                guard CTFontGetGlyphsForCharacters(font, &character, &glyph, 1) else { throw AtlasError.font }
            }
            if arguments.count == 4 {
                ids.append(Int(glyph))
                widths.append(Int(CTFontGetAdvancesForGlyphs(reference, .horizontal, &glyph, nil, 1).rounded()))
            }
            atlas.append(contentsOf: try raster(glyph, font: font))
        }
        if arguments.count == 4 {
            guard let header = CTFontCopyTable(font, 0x68686561, []) as Data?, header.count >= 36,
                  let metrics = CTFontCopyTable(font, 0x686d7478, []) as Data? else { throw AtlasError.font }
            let input: [String: Any] = ["число": CTFontGetGlyphCount(font),
                "полных": Int(header[34]) * 256 + Int(header[35]), "байты": Array(metrics), "номера": ids]
            let url = URL(fileURLWithPath: arguments[3])
            try JSONSerialization.data(withJSONObject: input, options: .sortedKeys).write(to: url)
            try JSONEncoder().encode(widths).write(to: url.appendingPathExtension("widths"))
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
