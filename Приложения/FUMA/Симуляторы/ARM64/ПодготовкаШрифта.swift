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
        #if FUMA_MEDIA_EDITOR
        if arguments.count == 4 && arguments[1] == "--маски" {
            struct Line: Decodable { let позиции: [Int] }
            let atlas = try Data(contentsOf: URL(fileURLWithPath: arguments[2]).appendingPathExtension("atlas"))
            let line = try JSONDecoder().decode(Line.self, from: Data(contentsOf: URL(fileURLWithPath: arguments[3])))
            let text = Array("Privet, FUMA!".utf8)
            guard atlas.count == 191 * 40 * 40, line.позиции.count == text.count + 1 else { throw AtlasError.font }
            func glyph(_ code: UInt8) -> Data {
                let start = Int(code - 32) * 1600
                return atlas.subdata(in: start..<start + 1600)
            }
            func columns(_ code: UInt8) -> Int {
                let mask = glyph(code)
                return (0..<40).filter { x in (0..<40).contains { y in mask[y * 40 + x] != 0 } }.count
            }
            guard columns(87) > 18, columns(105) < 10, columns(32) == 0 else { throw AtlasError.font }
            // Эталон наложения для сравнения с будущим растром гостя.
            var row = Data(count: 1600 * 40)
            var inputs = Data(), answers = Data(), glyphs = Data([0xff])
            let encoder = JSONEncoder()
            for (code, origin) in zip(text, line.позиции) {
                guard (4...1564).contains(origin) else { throw AtlasError.font }
                let mask = glyph(code)
                glyphs.append(UInt8(origin & 255))
                glyphs.append(UInt8(origin >> 8))
                glyphs.append(mask)
                for y in 0..<40 {
                    let p = y * 1600 + origin - 4
                    let pairs = (0..<40).map { [row[p + $0], mask[y * 40 + $0]] }
                    inputs.append(Data("[\(origin),\(y),".utf8))
                    inputs.append(try encoder.encode(pairs))
                    inputs.append(Data("]\n".utf8))
                    answers.append(Data("[\(p),".utf8))
                    answers.append(try encoder.encode(pairs.map { max($0[0], $0[1]) }))
                    answers.append(Data("]\n".utf8))
                }
                for i in mask.indices where mask[i] != 0 {
                    let p = (i / 40) * 1600 + origin - 4 + i % 40
                    row[p] = max(row[p], mask[i])
                }
            }
            let target = URL(fileURLWithPath: arguments[3])
            try glyphs.write(to: target.appendingPathExtension("glyphs"))
            try inputs.write(to: target.appendingPathExtension("inputs"))
            try answers.write(to: target.appendingPathExtension("answers"))
            try row.write(to: URL(fileURLWithPath: arguments[3]).appendingPathExtension("mask"))
            return
        }
        #endif
        guard let provider = CGDataProvider(url: URL(fileURLWithPath: arguments[1]) as CFURL),
              let graphicsFont = CGFont(provider) else { throw AtlasError.font }
        #if FUMA_MEDIA_EDITOR
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 30, nil, nil)
        #else
        let font = CTFontCreateWithGraphicsFont(graphicsFont, 12, nil, nil)
        #endif
        let characters = Array(0x20...0x7e) + Array(0x400...0x45f)
        var atlas = Data()
        var natural = Data()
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
                #if FUMA_MEDIA_EDITOR
                natural.append(contentsOf: try raster(glyph, font: font, natural: true))
                #endif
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
            if !natural.isEmpty { try natural.write(to: url.appendingPathExtension("atlas")) }
            try JSONEncoder().encode(widths).write(to: url.appendingPathExtension("widths"))
        }
        try atlas.write(to: URL(fileURLWithPath: arguments[2]))
    }

    private static func raster(_ glyph: CGGlyph, font: CTFont, natural: Bool = false) throws -> [UInt8] {
        #if FUMA_MEDIA_EDITOR
        let width = natural ? 40 : 20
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
                    let scale = natural ? 1 : min(1, 18 / box.width)
                    if natural && (box.minX < -4 || box.maxX > 36 || box.minY < -10 || box.maxY > 30) {
                        FileHandle.standardError.write(Data("Глиф \(glyph) вне маски \(box)\n".utf8))
                        exit(1)
                    }
                    context.translateBy(x: natural ? 4 : 10 - box.midX * scale, y: 10)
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
