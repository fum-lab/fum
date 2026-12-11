import CoreGraphics
import CoreText
import Foundation
import FUMStructuringOperatorMemory

private struct Реплика: Decodable {
    let номер, начало, конец: Int
    let текст: String
}

private enum ОшибкаВыпуска: Error { case вход, графика }

@main
private enum РисованныйАватар {
    static func main() throws {
        let аргументы = CommandLine.arguments
        guard аргументы.count == 4 else { throw ОшибкаВыпуска.вход }
        let pcm = try Data(contentsOf: URL(fileURLWithPath: аргументы[1]))
        let реплики = try JSONDecoder().decode([Реплика].self, from: Data(contentsOf: URL(fileURLWithPath: аргументы[2])))
        let отсчётовНаКадр = 1000  // 24 000 Гц / 24 кадра в секунду
        let ширина = 640
        let высота = 360
        guard !pcm.isEmpty, pcm.count.isMultiple(of: отсчётовНаКадр * 2),
              реплики.allSatisfy({ 0 <= $0.начало && $0.начало < $0.конец && $0.конец <= pcm.count / 2 })
        else { throw ОшибкаВыпуска.вход }
        guard let кадр = CGContext(data: nil, width: ширина, height: высота, bitsPerComponent: 8,
            bytesPerRow: ширина * 4, space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo.byteOrder32Big.union(.init(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)).rawValue),
              let байты = кадр.data else { throw ОшибкаВыпуска.графика }

        let числоКадров = pcm.count / (отсчётовНаКадр * 2)
        let энергии = (0..<числоКадров).map { номер in
            let начало = номер * отсчётовНаКадр
            return (начало..<начало + отсчётовНаКадр).reduce(Int64(0)) { сумма, i in
                let значение = Int64(Int16(bitPattern: UInt16(pcm[2 * i]) | UInt16(pcm[2 * i + 1]) << 8))
                return сумма + значение * значение
            }
        }
        let граф = try ОпределениеОператора.разобрать(Data(contentsOf: URL(fileURLWithPath: аргументы[3])))
        var высоты: [Int] = []
        for начало in stride(from: 0, to: числоКадров, by: 64) {
            let блок = энергии[начало..<min(начало + 64, числоКадров)]
            let вход = try JSONEncoder().encode(Array(блок))
            let ответ = try AutomationExecutor.выполнить(граф, вход: .текст(String(decoding: вход, as: UTF8.self)))
            guard case .текст(let json) = ответ.результат else { throw ОшибкаВыпуска.вход }
            let значения = try JSONDecoder().decode([Int].self, from: Data(json.utf8))
            guard значения.count == блок.count, значения.allSatisfy({ (3...26).contains($0) })
            else { throw ОшибкаВыпуска.вход }
            высоты.append(contentsOf: значения)
        }

        for (номер, высотаРта) in высоты.enumerated() {
            let начало = номер * отсчётовНаКадр
            let окно = начало..<начало + отсчётовНаКадр
            let реплика = реплики.first { $0.начало < окно.upperBound && окно.lowerBound < $0.конец }
            нарисовать(кадр, высотаРта: высотаРта, реплика: реплика)
            try FileHandle.standardOutput.write(contentsOf: Data(bytes: байты, count: ширина * высота * 4))
        }
    }

    private static func нарисовать(_ кадр: CGContext, высотаРта: Int, реплика: Реплика?) {
        func цвет(_ rgb: UInt32) -> CGColor {
            CGColor(red: Double(rgb >> 16 & 255) / 255, green: Double(rgb >> 8 & 255) / 255,
                    blue: Double(rgb & 255) / 255, alpha: 1)
        }
        func панель(_ x: Int, _ y: Int, _ w: Int, _ h: Int, _ radius: CGFloat, _ rgb: UInt32) {
            кадр.setFillColor(цвет(rgb))
            кадр.addPath(CGPath(roundedRect: CGRect(x: x, y: y, width: w, height: h),
                                cornerWidth: radius, cornerHeight: radius, transform: nil))
            кадр.fillPath()
        }
        func надпись(_ текст: String, _ x: Int, _ y: Int, _ размер: CGFloat, _ rgb: UInt32) {
            let font = CTFontCreateWithName("Helvetica Neue" as CFString, размер, nil)
            let attributes = [kCTFontAttributeName: font, kCTForegroundColorAttributeName: цвет(rgb)] as CFDictionary
            let строка = CTLineCreateWithAttributedString(CFAttributedStringCreate(nil, текст as CFString, attributes))
            кадр.textPosition = CGPoint(x: x, y: y)
            CTLineDraw(строка, кадр)
        }

        панель(0, 0, 640, 360, 0, 0x101f2a)
        панель(25, 82, 346, 248, 24, 0x17464a)
        панель(390, 82, 225, 248, 24, 0x20343f)
        панель(25, 21, 590, 45, 12, 0x20343f)
        панель(153, 102, 90, 43, 16, 0x6ab5a5)
        панель(125, 139, 146, 132, 28, 0xffcb82)
        панель(139, 183, 118, 62, 18, 0x22343e)
        панель(165, 212, 13, 13, 6, 0xf1ffeb)
        панель(218, 212, 13, 13, 6, 0xf1ffeb)
        панель(184, 197 - высотаРта / 2, 28, высотаРта, 2, 0xffe6b2)
        панель(194, 269, 8, 22, 4, 0xffcb82)
        панель(189, 288, 18, 18, 9, 0x6ab5a5)
        надпись("FUMA", 413, 270, 37, 0xf1ffeb)
        надпись("Видеопилот", 415, 239, 20, 0xffcb82)
        надпись("Синтетическая", 415, 183, 17, 0xc3dad4)
        надпись("редакция", 415, 159, 17, 0xc3dad4)
        if let реплика {
            надпись(String(format: "%02d", реплика.номер + 1), 415, 105, 23, 0x6ab5a5)
            надпись(реплика.текст, 40, 37, 17, 0xf1ffeb)
        }
    }
}
