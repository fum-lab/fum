// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import ShazamKit

extension КаталогAPI {
    mutating func б00830c37d6b44c020301abd4() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ShazamKit.SHSession.matchStreamingBuffer(SHSession,AVFAudio.AVAudioPCMBuffer,AVFAudio.AVAudioTime?)", "Void", "{ $0.matchStreamingBuffer($1, at: $2) } as @MainActor @Sendable (SHSession, AVFAudio.AVAudioPCMBuffer, AVFAudio.AVAudioTime?) -> Void", { $0.matchStreamingBuffer($1, at: $2) } as @MainActor @Sendable (SHSession, AVFAudio.AVAudioPCMBuffer, AVFAudio.AVAudioTime?) -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("ShazamKit.SHSignatureGenerator.append(SHSignatureGenerator,AVFAudio.AVAudioPCMBuffer,AVFAudio.AVAudioTime?) throws", "Void", "{ try $0.append($1, at: $2) } as @MainActor @Sendable (SHSignatureGenerator, AVFAudio.AVAudioPCMBuffer, AVFAudio.AVAudioTime?) throws -> Void", { try $0.append($1, at: $2) } as @MainActor @Sendable (SHSignatureGenerator, AVFAudio.AVAudioPCMBuffer, AVFAudio.AVAudioTime?) throws -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
