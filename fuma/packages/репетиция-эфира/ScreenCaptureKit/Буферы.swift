import os
import AVFoundation
import Synchronization

@available(macOS 15, *)
public final class БуферыЭфира: Sendable {
    public enum Ошибка: Error { case исчерпано, закрыто, нетБуфера, переполнение }
    private let глубина: Int

    init(глубина: Int) throws {
        guard глубина > 0 else { throw Ошибка.исчерпано }
        self.глубина = глубина
    }

    private static let последний = Mutex<Int64>(0)
    private struct Состояние {
        var закрыто = false
        var причина: Error?
        var порции = [Int64: ПорцияЭфира]()
        var последнийКадр: Int64?
        var концы = [Int64: Int64]()
    }
    // Заимствованные объекты Core Media не покидают защищённое состояние.
    private let память = OSAllocatedUnfairLock(uncheckedState: Состояние())

    func пропускКадра() {
        память.withLockUnchecked { $0.последнийКадр = nil }
    }

    func повтор(_ t: CMTime, открытие: Int64, экземпляр: String, шкала: CMTimeScale) -> (CMSampleBuffer, Int64)? {
        память.withLockUnchecked { состояние in
            guard !состояние.закрыто, let n = состояние.последнийКадр,
                  let p = состояние.порции[n], p.время < t, p.шкала == шкала,
                  p.открытие == открытие, p.экземпляр.utf8.elementsEqual(экземпляр.utf8),
                  p.буфер.isValid, p.буфер.imageBuffer != nil else { return nil }
            let время = CMSampleTimingInfo(duration: .invalid, presentationTimeStamp: t, decodeTimeStamp: .invalid)
            guard let копия = try? CMSampleBuffer(copying: p.буфер, withNewTiming: [время]) else { return nil }
            return (копия, n)
        }
    }

    func сохранить(_ порция: ПорцияЭфира, после: Int64? = nil) throws -> ПорцияЭфира.Ссылка {
        let номер = try Self.последний.withLock { n in
            guard n < Int64.max else { throw Ошибка.исчерпано }
            n += 1
            return n
        }
        let ссылка = try порция.ссылка(номер)
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            if let после {
                guard состояние.последнийКадр == после, состояние.порции[после] != nil else { throw Ошибка.нетБуфера }
            }
            let занято = состояние.порции.values.count { $0.канал == порция.канал }
            guard занято < глубина else { throw Ошибка.переполнение }
            if порция.канал == .кадр {
                if let номерДо = состояние.последнийКадр, let до = состояние.порции[номерДо],
                   до.открытие == порция.открытие, до.шкала == порция.шкала,
                   до.экземпляр.utf8.elementsEqual(порция.экземпляр.utf8),
                   номерДо < номер, до.время < порция.время, !до.буфер.duration.isValid {
                    состояние.концы[номерДо] = ссылка.время
                }
                состояние.последнийКадр = номер
            }
            состояние.порции[номер] = порция
        }
        return ссылка
    }

    private func совпадает(_ ключ: ПорцияЭфира.Ссылка, с порцией: ПорцияЭфира) -> Bool {
        guard let исходная = try? порцией.ссылка(ключ.номер) else { return false }
        return исходная.время == ключ.время && исходная.открытие == ключ.открытие
            && исходная.экземпляр.utf8.elementsEqual(ключ.экземпляр.utf8)
    }

    func актуальная(_ ключ: ПорцияЭфира.Ссылка, канал: ПорцияЭфира.Канал) throws -> ПорцияЭфира.Ссылка {
        try память.withLockUnchecked { состояние in
            guard let порция = состояние.порции[ключ.номер] else {
                return .init(время: ключ.время, открытие: ключ.открытие, экземпляр: ключ.экземпляр, номер: 0)
            }
            guard порция.канал == канал, совпадает(ключ, с: порция) else { throw Ошибка.нетБуфера }
            return ключ
        }
    }

    public func освободить(_ ссылка: ПорцияЭфира.Ссылка) {
        память.withLockUnchecked { состояние in
            guard let порция = состояние.порции[ссылка.номер],
                  совпадает(ссылка, с: порция) else { return }
            состояние.порции[ссылка.номер] = nil
            состояние.концы[ссылка.номер] = nil
        }
    }

    var закрыто: Bool {
        память.withLockUnchecked { $0.закрыто }
    }

    func покаОткрыто(_ принять: () throws -> Bool) rethrows -> Bool? {
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { return false }
            return try принять() ? true : nil
        }
    }

    var причинаОстановки: Error? { память.withLockUnchecked { $0.причина } }

    func закрыть(с ошибкой: Error? = nil) {
        память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { return }
            состояние.причина = ошибкой
            состояние.закрыто = true
            состояние.порции.removeAll()
            состояние.концы.removeAll()
            состояние.последнийКадр = nil
        }
    }

    @available(macOS 26, *)
    private func скопировать(_ номер: Int64, канал: ПорцияЭфира.Канал,
                             _ копия: (ПорцияЭфира) throws -> ЗаписьЭфира.Порция) throws -> ЗаписьЭфира.Порция? {
        guard номер != 0 else { return nil }
        return try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { return nil }
            guard let p = состояние.порции[номер], p.канал == канал else { throw Ошибка.нетБуфера }
            let результат = try копия(p)
            состояние.порции[номер] = nil
            состояние.концы[номер] = nil
            return результат
        }
    }

    @available(macOS 26, *)
    public func звук(_ срез: СрезЗвука, позиция: CMTime, формат: AVAudioFormat) throws -> ЗаписьЭфира.Порция {
        let звук = try скопировать(срез.номер, канал: .микрофон) { p in
            try срез.подготовить(p, адрес: срез.номер, позиция: позиция, выход: формат)
        }
        return try звук ?? срез.замена(формат: формат, позиция: позиция)
    }

    @available(macOS 26, *)
    public func кадр(_ срез: СрезПотока, ширина: Int, высота: Int, позиция: CMTime,
                     длительность: CMTime) throws -> CMReadySampleBuffer<CMSampleBuffer.DynamicContent> {
        let кадр = try скопировать(срез.номерКадра, канал: .кадр) { p in
            guard let b = p.буфер.imageBuffer else { throw Ошибка.нетБуфера }
            return try СрезПотока.кадр(b, ширина: ширина, высота: высота, позиция: позиция, длительность: длительность)
        }
        return try кадр ?? СрезПотока.кадр(nil, ширина: ширина, высота: высота, позиция: позиция, длительность: длительность)
    }

    @available(macOS 26, *)
    func собратьМикрофон(_ ключи: [ПорцияЭфира.Ссылка], граф: СтыкМикрофона, формат: AVAudioFormat,
                         начало: Int64, длина: AVAudioFrameCount, ноль: CMTime, пауза: CMTime, использован: () -> Void = {}) throws -> AVAudioPCMBuffer {
        guard ключи.count <= глубина else { throw Ошибка.переполнение }
        let блоки = try ключи.map { ключ -> (CMTime, AVAudioPCMBuffer) in
            let (время, копия) = try память.withLockUnchecked { состояние -> (CMTime, AVAudioPCMBuffer) in
                guard !состояние.закрыто else { throw Ошибка.закрыто }
                guard let p = состояние.порции[ключ.номер], p.канал == .микрофон,
                      совпадает(ключ, с: p) else { throw Ошибка.нетБуфера }
                let s = p.буфер
                guard s.isValid, s.dataReadiness == .ready, s.presentationTimeStamp == p.время,
                      let описание = s.formatDescription, описание.mediaSubType == .linearPCM,
                      let размер = AVAudioFrameCount(exactly: s.numSamples), размер > 0
                else { throw ЗаписьЭфира.Ошибка.формат }
                let вход = AVAudioFormat(cmAudioFormatDescription: описание)
                guard вход.channelCount == формат.channelCount, вход.sampleRate == формат.sampleRate,
                      let b = AVAudioPCMBuffer(pcmFormat: вход, frameCapacity: размер)
                else { throw ЗаписьЭфира.Ошибка.формат }
                b.frameLength = размер
                try s.copyPCMData(fromRange: 0..<s.numSamples, into: b.mutableAudioBufferList)
                return (p.время, b)
            }
            return (время, try СрезЗвука.преобразовать(копия, в: формат))
        }
        let итог = try граф.собрать(блоки, формат: формат, начало: начало, длина: длина, ноль: ноль, пауза: пауза, использован: использован)
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            guard ключи.allSatisfy({ состояние.порции[$0.номер] != nil }) else { throw Ошибка.нетБуфера }
        }
        return итог
    }

    @available(macOS 26, *)
    func звукКадра(граф: СтыкМикрофона, формат: AVAudioFormat, начало: Int64, длина: AVAudioFrameCount,
                   ноль: CMTime, пауза: CMTime, позиция: CMTime) throws -> ЗаписьЭфира.Порция {
        let ключи = try память.withLockUnchecked { состояние -> [ПорцияЭфира.Ссылка] in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            return try состояние.порции.compactMap { номер, p in
                p.канал == .микрофон ? try p.ссылка(номер) : nil
            }.sorted { $0.номер < $1.номер }
        }
        var израсходовано = 0
        let итог = try собратьМикрофон(ключи, граф: граф, формат: формат, начало: начало,
            длина: длина, ноль: ноль, пауза: пауза) { израсходовано += 1 }
        let порция = try СрезЗвука.порция(итог, позиция: позиция)
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            guard ключи.allSatisfy({ состояние.порции[$0.номер] != nil }) else { throw Ошибка.нетБуфера }
            for ключ in ключи.prefix(израсходовано) { состояние.порции[ключ.номер] = nil }
        }
        return порция
    }

    func безДлительности(_ ключ: ПорцияЭфира.Ссылка) throws -> Bool {
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            guard let p = состояние.порции[ключ.номер], p.канал == .кадр, совпадает(ключ, с: p)
            else { throw Ошибка.нетБуфера }
            return !p.буфер.duration.isValid
        }
    }

    func подтвердить(_ событие: ПриёмЭфира.Событие, в история: inout ДоставкаКадра,
                     шкала: CMTimeScale, до следующего: Int64? = nil) throws {
        guard case .данные(let канал, let ключ, let число) = событие else { throw Ошибка.нетБуфера }
        let интервал = try память.withLockUnchecked { состояние -> Range<Int64> in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            guard let p = состояние.порции[ключ.номер], p.канал == канал, совпадает(ключ, с: p),
                  шкала > 0, p.шкала == шкала, p.буфер.isValid, p.буфер.dataReadiness == .ready,
                  p.буфер.presentationTimeStamp == p.время, число > 0, p.буфер.numSamples == число
            else { throw Ошибка.нетБуфера }
            let срок = p.буфер.duration
            if канал == .кадр && !срок.isValid {
                guard let конец = состояние.концы[ключ.номер], конец > ключ.время, следующего == nil || следующего == конец
                else { throw Ошибка.нетБуфера }
                return ключ.время..<конец
            }
            guard срок.isNumeric, срок.epoch == 0, !срок.hasBeenRounded, срок > .zero
            else { throw Ошибка.нетБуфера }
            let шаг = срок.convertScale(шкала, method: .default)
            let (конец, сбой) = ключ.время.addingReportingOverflow(шаг.value)
            guard шаг.isNumeric, !шаг.hasBeenRounded, шаг.timescale == шкала, шаг == срок, !сбой
            else { throw Ошибка.нетБуфера }
            if канал == .микрофон {
                guard let f = p.буфер.formatDescription?.audioStreamBasicDescription,
                      let частота = CMTimeScale(exactly: f.mSampleRate), частота > 0,
                      CMTime(value: Int64(число), timescale: частота) == срок else { throw Ошибка.нетБуфера }
            }
            return ключ.время..<конец
        }
        var новая = история
        switch канал {
        case .кадр: try новая.принять(окно: [.данные(интервал)], звук: [])
        case .микрофон: try новая.принять(окно: [], звук: [.данные(интервал)])
        }
        try память.withLockUnchecked { состояние in
            guard !состояние.закрыто else { throw Ошибка.закрыто }
            guard состояние.порции[ключ.номер] != nil else { throw Ошибка.нетБуфера }
            история = новая
        }
    }
}
