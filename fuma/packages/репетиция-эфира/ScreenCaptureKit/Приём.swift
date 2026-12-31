import Foundation
import ScreenCaptureKit

@available(macOS 15, *)
public struct ПорцияЭфира {
    public enum Канал: Sendable { case кадр, микрофон }
    public let канал: Канал
    public let буфер: CMSampleBuffer
    public let время: CMTime
    public let открытие: Int64
    public let экземпляр: String
    public let шкала: CMTimeScale

    // Номер назначает хранилище. Нуль оставлен для закрытого выхода.
    public struct Ссылка: Encodable, Sendable {
        let время, открытие: Int64
        let экземпляр: String
        let номер: Int64

        public func encode(to encoder: Encoder) throws {
            var поля = encoder.unkeyedContainer()
            try поля.encode(время)
            try поля.encode(открытие)
            try поля.encode(экземпляр)
            try поля.encode(номер)
        }
    }

    public func ссылка(_ номер: Int64) throws -> Ссылка {
        guard номер > 0 else { throw ИсточникЭфира.Ошибка.отказ }
        return try метка(номер)
    }

    fileprivate func метка(_ номер: Int64) throws -> Ссылка {
        let метка = время.convertScale(шкала, method: .default)
        guard метка.isNumeric, !время.hasBeenRounded, !метка.hasBeenRounded, метка == время else { throw ИсточникЭфира.Ошибка.отказ }
        return Ссылка(время: метка.value, открытие: открытие, экземпляр: экземпляр, номер: номер)
    }
}

@available(macOS 15, *)
public final class ПриёмЭфира: NSObject, SCStreamOutput, SCStreamDelegate, Sendable {
    public struct МеткаПаузы: Sendable, Codable {
        public let время, открытие: Int64
        public let шкала: CMTimeScale
        public let экземпляр: String

        public func входГраницы(прошлое: Int64, сцена: String) throws -> Data {
            let было: [Any] = [прошлое, открытие, сцена, экземпляр]
            return try JSONSerialization.data(withJSONObject: [было, время, ["пауза"], ""] as [Any])
        }
    }

    public enum Событие: Sendable {
        case пауза(МеткаПаузы)
        case данные(ПорцияЭфира.Канал, ПорцияЭфира.Ссылка, Int)
        case пропуск(SCStreamOutputType, CMTime)
        case переполнение(ПорцияЭфира.Канал, ПорцияЭфира.Ссылка, Int)
        case послеОстановки(ПорцияЭфира.Канал, ПорцияЭфира.Ссылка, Int)
        case остановка(Error)
    }
    let буферы: БуферыЭфира
    let команды = КомандыЭфира()
    let стенд: КлючСтенда?
    private let экземпляр: String
    var выбор: СнимокУправления.Открытие { (открытие, экземпляр) }
    private let открытие: Int64
    let шкала: CMTimeScale
    private let принять: @Sendable (Событие) -> Void
    let срокОжидания: Duration

    init(источник: ИсточникЭфира, открытие: Int64, шкала: CMTimeScale,
         глубина: Int = SCStreamConfiguration().queueDepth, стенд: КлючСтенда? = nil,
         принять: @escaping @Sendable (Событие) -> Void) throws {
        guard открытие > 0, шкала > 0 else { throw ИсточникЭфира.Ошибка.отказ }
        буферы = try БуферыЭфира(глубина: глубина)
        self.стенд = стенд
        срокОжидания = .seconds(Double(глубина) / Double(источник.частота))
        self.экземпляр = источник.экземпляр
        self.открытие = открытие
        self.шкала = шкала
        self.принять = принять
    }

    func журнал(_ снимок: СнимокУправления) throws -> ЖурналВыдачи {
        guard снимок.выбор.0 == открытие, снимок.выбор.1.utf8.elementsEqual(экземпляр.utf8)
        else { throw ИсточникЭфира.Ошибка.подмена }
        return ЖурналВыдачи(снимок, буферы: буферы, команды: команды)
    }

    public func stream(_ stream: SCStream, didStopWithError error: Error) {
        остановка(error)
    }

    func пауза(_ момент: CMTime) {
        буферы.закрыть()
        let t = момент.convertScale(шкала, method: .roundTowardNegativeInfinity)
        guard t.isNumeric, t.epoch == 0, t.value >= 0 else {
            принять(.остановка(ИсточникЭфира.Ошибка.отказ))
            return
        }
        принять(.пауза(МеткаПаузы(время: t.value, открытие: открытие, шкала: шкала, экземпляр: экземпляр)))
    }

    func остановка(_ error: Error) {
        буферы.закрыть(с: error)
        принять(.остановка(error))
    }

    public func stream(_ stream: SCStream, didOutputSampleBuffer sampleBuffer: CMSampleBuffer,
                       of type: SCStreamOutputType) {
        доставить(sampleBuffer, type)
    }

    func доставить(_ sampleBuffer: CMSampleBuffer, _ type: SCStreamOutputType) {
        if буферы.причинаОстановки as? БуферыЭфира.Ошибка == .переполнение { return }
        let состояние = type == .screen && sampleBuffer.isValid ? статус(sampleBuffer) : nil
        if состояние == .suspended || состояние == .blank || состояние == .stopped {
            остановка(ИсточникЭфира.Ошибка.отказ)
            return
        }
        if состояние == .idle {
            let t = sampleBuffer.presentationTimeStamp
            if t.isNumeric, t.epoch == 0, t >= .zero, !t.hasBeenRounded,
               let (кадр, номер) = буферы.повтор(t, открытие: открытие, экземпляр: экземпляр, шкала: шкала),
               let вход = наШкалеЗаписи(кадр, type) {
                передать(событие(вход, type, после: номер))
            } else {
                буферы.пропускКадра()
                принять(.пропуск(type, t))
            }
            return
        }
        guard let вход = наШкалеЗаписи(sampleBuffer, type) else {
            if type == .screen { буферы.пропускКадра() }
            принять(.пропуск(type, sampleBuffer.presentationTimeStamp))
            return
        }
        передать(событие(вход, type))
    }

    private func передать(_ событие: Событие) {
        if case .переполнение = событие {
            остановка(БуферыЭфира.Ошибка.переполнение)
        } else {
            принять(событие)
        }
    }

    private func наШкалеЗаписи(_ s: CMSampleBuffer, _ тип: SCStreamOutputType) -> CMSampleBuffer? {
        let t = s.presentationTimeStamp
        guard t.isNumeric, t.epoch == 0, t >= .zero, !t.hasBeenRounded else { return nil }
        let шаг = t.convertScale(шкала, method: .default)
        guard шаг.isNumeric, шаг.timescale == шкала else { return nil }
        if шаг == t { return s }
        guard Int64(t.timescale) > 2 * Int64(шкала), s.isValid, s.dataReadiness == .ready,
              s.numSamples > 0 else { return nil }
        let срок: CMTime
        switch тип {
        case .screen:
            guard s.numSamples == 1 else { return nil }
            срок = .invalid
        case .microphone:
            guard let f = s.formatDescription?.audioStreamBasicDescription,
                  f.mFormatID == kAudioFormatLinearPCM, f.mSampleRate == Double(шкала),
                  s.duration == CMTime(value: Int64(s.numSamples), timescale: шкала),
                  !s.duration.hasBeenRounded else { return nil }
            срок = CMTime(value: 1, timescale: шкала)
        default: return nil
        }
        let начало = CMTime(value: шаг.value, timescale: шкала)
        let время = CMSampleTimingInfo(duration: срок, presentationTimeStamp: начало, decodeTimeStamp: .invalid)
        return try? CMSampleBuffer(copying: s, withNewTiming: [время])
    }

    func событие(_ sampleBuffer: CMSampleBuffer, _ type: SCStreamOutputType, после: Int64? = nil) -> Событие {
        guard let данные = порция(sampleBuffer, type) else {
            if type == .screen { буферы.пропускКадра() }
            return .пропуск(type, sampleBuffer.presentationTimeStamp)
        }
        do {
            let ссылка = try буферы.сохранить(данные, после: после)
            return .данные(данные.канал, ссылка, sampleBuffer.numSamples)
        } catch let ошибка as БуферыЭфира.Ошибка where ошибка == .закрыто || ошибка == .переполнение {
            if type == .screen { буферы.пропускКадра() }
            guard let пропуск = try? данные.метка(0) else {
                return .пропуск(type, sampleBuffer.presentationTimeStamp)
            }
            return ошибка == .закрыто
                ? .послеОстановки(данные.канал, пропуск, sampleBuffer.numSamples)
                : .переполнение(данные.канал, пропуск, sampleBuffer.numSamples)
        } catch {
            if type == .screen { буферы.пропускКадра() }
            return .пропуск(type, sampleBuffer.presentationTimeStamp)
        }
    }

    private func статус(_ s: CMSampleBuffer) -> SCFrameStatus? {
        guard let записи = CMSampleBufferGetSampleAttachmentsArray(s, createIfNecessary: false)
                as? [[SCStreamFrameInfo: Any]], let код = записи.first?[.status] as? Int else { return nil }
        return SCFrameStatus(rawValue: код)
    }

    func порция(_ s: CMSampleBuffer, _ тип: SCStreamOutputType) -> ПорцияЭфира? {
        let t = s.presentationTimeStamp
        guard s.isValid, s.dataReadiness == .ready, s.numSamples > 0,
              t.isNumeric, t.epoch == 0, t >= .zero else { return nil }
        let канал: ПорцияЭфира.Канал
        switch тип {
        case .screen:
            guard s.imageBuffer != nil, статус(s) == .complete else { return nil }
            канал = .кадр
        case .microphone:
            guard s.formatDescription?.mediaType == .audio, s.dataBuffer != nil else { return nil }
            канал = .микрофон
        default:
            return nil
        }
        return ПорцияЭфира(канал: канал, буфер: s, время: t, открытие: открытие,
                           экземпляр: экземпляр, шкала: шкала)
    }
}
