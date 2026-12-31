import AVFoundation

@available(macOS 26, *)
public final class ЗаписьЭфира {
    public enum Ошибка: Error { case формат, запись }
    private let файл: AVAssetWriter
    private let видео, звук: AVAssetWriterInput.SampleBufferReceiver

    public init(адрес: URL, ширина: Int, высота: Int, частота: Double, каналы: Int) throws {
        guard адрес.isFileURL, ширина > 0, высота > 0, частота.isFinite, частота > 0, каналы > 0
        else { throw Ошибка.формат }
        let файл = try AVAssetWriter(url: адрес, fileType: .mov)
        let v = AVAssetWriterInput(mediaType: .video, outputSettings: [
            AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: ширина, AVVideoHeightKey: высота,
            AVVideoCompressionPropertiesKey: [AVVideoAllowFrameReorderingKey: false, AVVideoMaxKeyFrameIntervalKey: 1, AVVideoQualityKey: 1.0]])
        let a = AVAssetWriterInput(mediaType: .audio, outputSettings: [
            AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: частота, AVNumberOfChannelsKey: каналы,
            AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false,
            AVLinearPCMIsBigEndianKey: false, AVLinearPCMIsNonInterleaved: false])
        guard файл.canAdd(v), файл.canAdd(a) else { throw Ошибка.формат }
        self.файл = файл
        видео = файл.inputReceiver(for: v)
        звук = файл.inputReceiver(for: a)
        try файл.start()
        файл.startSession(atSourceTime: .zero)
    }

    public typealias Порция = CMReadySampleBuffer<CMSampleBuffer.DynamicContent>

    @discardableResult
    public func записать(кадр: Порция, звук: Порция, заставка: Порция, тишина: Порция,
                         допуск: ДопускЭфира, журнал: ЖурналВыдачи, послеКадра: () -> Void = {}) async throws -> (кадр: Порция, звук: Порция) {
        guard кадр.presentationTimeStamp == заставка.presentationTimeStamp,
              звук.presentationTimeStamp == тишина.presentationTimeStamp,
              кадр.duration == заставка.duration, звук.duration == тишина.duration
        else { throw Ошибка.формат }
        let принят = try await журнал.передать(допуск) { try принять(кадр, в: видео) }
        if !принят { try await видео.append(заставка) }
        послеКадра()
        if принят, try await журнал.передать(допуск, приём: { try принять(звук, в: self.звук) }) { return (кадр, звук) }
        try await self.звук.append(тишина)
        return (принят ? кадр : заставка, тишина)
    }

    private func принять(_ порция: Порция, в канал: AVAssetWriterInput.SampleBufferReceiver) throws -> Bool {
        guard файл.status == .writing else { throw файл.error ?? Ошибка.запись }
        return try канал.appendImmediately(порция)
    }

    public func завершить(до конец: CMTime) async throws {
        видео.finish()
        звук.finish()
        файл.endSession(atSourceTime: конец)
        await файл.finishWriting()
        guard файл.status == .completed else { throw файл.error ?? Ошибка.запись }
    }

    public func отменить() { файл.cancelWriting() }
}
