// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import SoundAnalysis

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бaa254754a82afe6e1fe5c8ea_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SoundAnalysis.SNAudioStreamAnalyzer.analyze(SNAudioStreamAnalyzer,AVFAudio.AVAudioBuffer,AVFAudio.AVAudioFramePosition)", "Void", "{ $0.analyze($1, atAudioFramePosition: $2) } as @MainActor @Sendable (SNAudioStreamAnalyzer, AVFAudio.AVAudioBuffer, AVFAudio.AVAudioFramePosition) -> Void", { $0.analyze($1, atAudioFramePosition: $2) } as @MainActor @Sendable (SNAudioStreamAnalyzer, AVFAudio.AVAudioBuffer, AVFAudio.AVAudioFramePosition) -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("SoundAnalysis.SNAudioStreamAnalyzer.init(format:AVFAudio.AVAudioFormat)", "SNAudioStreamAnalyzer", "{ SNAudioStreamAnalyzer(format: $0) } as @MainActor @Sendable (AVFAudio.AVAudioFormat) -> SNAudioStreamAnalyzer", { SNAudioStreamAnalyzer(format: $0) } as @MainActor @Sendable (AVFAudio.AVAudioFormat) -> SNAudioStreamAnalyzer, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
#endif
