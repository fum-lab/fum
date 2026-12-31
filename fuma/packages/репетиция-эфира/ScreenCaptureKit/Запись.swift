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

    public func кадр(_ буфер: CMReadySampleBuffer<CMSampleBuffer.DynamicContent>) async throws {
        try await видео.append(буфер)
    }

    public func аудио(_ буфер: CMReadySampleBuffer<CMSampleBuffer.DynamicContent>) async throws {
        try await звук.append(буфер)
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
