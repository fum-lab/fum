import AppKit
import AVFoundation

@MainActor
public final class ПроигрывательАрхива {
    private let архив: АрхивРепетиции
    private let кадры: [АрхивРепетиции.Пакет]
    private let концы: [Int64]
    private let выбор: ВыпускЭфира
    private let узел = AVAudioPlayerNode()
    private let формат: AVAudioFormat

    public convenience init(архив: АрхивРепетиции, двигатель: AVAudioEngine,
                            шкала: Data, размер: Data, позиция: Data) throws {
        try self.init(архив: архив, двигатель: двигатель, граф: ВыпускЭфира(выпуск: шкала),
                      размер: ВыпускЭфира(выпуск: размер), выбор: ВыпускЭфира(выпуск: позиция))
    }

    init(архив: АрхивРепетиции, двигатель: AVAudioEngine, граф: ВыпускЭфира,
         размер: ВыпускЭфира, выбор: ВыпускЭфира) throws {
        var блоки = [АрхивРепетиции.Пакет]()
        _ = try архив.воспроизвести(граф, размер) { блоки.append($0) }
        self.архив = архив
        self.выбор = выбор
        кадры = блоки
        концы = блоки.map { $0.метка.value + $0.длительность.value }
        let частота = Double(архив.частота)
        guard let вход = AVAudioFormat(commonFormat: .pcmFormatInt16, sampleRate: частота,
                                       channels: 1, interleaved: true),
              let выход = AVAudioFormat(standardFormatWithSampleRate: частота, channels: 1),
              let перевод = AVAudioConverter(from: вход, to: выход)
        else { throw CocoaError(.coderInvalidValue) }
        формат = выход
        двигатель.attach(узел)
        двигатель.connect(узел, to: двигатель.mainMixerNode, format: выход)
        do {
            for блок in блоки {
                guard let длина = AVAudioFrameCount(exactly: блок.длительность.value),
                      let pcm = AVAudioPCMBuffer(pcmFormat: вход, frameCapacity: длина),
                      let канал = pcm.int16ChannelData?[0],
                      let звук = AVAudioPCMBuffer(pcmFormat: выход, frameCapacity: длина)
                else { throw CocoaError(.coderInvalidValue) }
                pcm.frameLength = длина
                блок.звук.copyBytes(to: UnsafeMutableRawPointer(канал).assumingMemoryBound(to: UInt8.self), count: блок.звук.count)
                try перевод.convert(to: звук, from: pcm)
                guard звук.frameLength == длина else { throw CocoaError(.coderInvalidValue) }
                узел.scheduleBuffer(звук, at: AVAudioTime(sampleTime: блок.метка.value, atRate: частота))
            }
        } catch {
            двигатель.detach(узел)
            throw error
        }
    }

    public func начать() { узел.play() }

    public func остановить(на холсте: NSImageView) {
        узел.stop()
        узел.engine?.detach(узел)
        холсте.image = nil
    }

    private struct Выбор: Decodable {
        let есть: Bool
        let индекс: Int
        init(from decoder: Decoder) throws {
            var поля = try decoder.unkeyedContainer()
            есть = try поля.decode(Bool.self)
            индекс = try поля.decode(Int.self)
            guard поля.isAtEnd else { throw CocoaError(.coderInvalidValue) }
        }
    }

    @discardableResult
    public func обновить(на холсте: NSImageView) throws -> Int? {
        guard узел.isPlaying, let время = узел.lastRenderTime,
              let позиция = узел.playerTime(forNodeTime: время),
              позиция.isSampleTimeValid, позиция.sampleRate == формат.sampleRate else {
            холсте.image = nil
            return nil
        }
        do {
            let вход = try JSONSerialization.data(withJSONObject: [позиция.sampleTime, концы] as [Any])
            let ответ: Выбор = try выбор.исполнить(вход)
            guard ответ.есть, кадры.indices.contains(ответ.индекс) else {
                холсте.image = nil
                return nil
            }
            try архив.показать(кадры[ответ.индекс], на: холсте)
            return ответ.индекс
        } catch {
            холсте.image = nil
            throw error
        }
    }
}
