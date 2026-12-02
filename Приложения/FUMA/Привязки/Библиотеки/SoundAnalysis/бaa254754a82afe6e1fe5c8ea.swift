// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import SoundAnalysis

extension КаталогAPI {
    mutating func бaa254754a82afe6e1fe5c8ea() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SoundAnalysis.SNAudioStreamAnalyzer.analyze(SNAudioStreamAnalyzer,AVFAudio.AVAudioBuffer,AVFAudio.AVAudioFramePosition)", "Void", "{ $0.analyze($1, atAudioFramePosition: $2) } as @MainActor @Sendable (SNAudioStreamAnalyzer, AVFAudio.AVAudioBuffer, AVFAudio.AVAudioFramePosition) -> Void", { $0.analyze($1, atAudioFramePosition: $2) } as @MainActor @Sendable (SNAudioStreamAnalyzer, AVFAudio.AVAudioBuffer, AVFAudio.AVAudioFramePosition) -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("SoundAnalysis.SNAudioStreamAnalyzer.init(format:AVFAudio.AVAudioFormat)", "SNAudioStreamAnalyzer", "{ SNAudioStreamAnalyzer(format: $0) } as @MainActor @Sendable (AVFAudio.AVAudioFormat) -> SNAudioStreamAnalyzer", { SNAudioStreamAnalyzer(format: $0) } as @MainActor @Sendable (AVFAudio.AVAudioFormat) -> SNAudioStreamAnalyzer, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
