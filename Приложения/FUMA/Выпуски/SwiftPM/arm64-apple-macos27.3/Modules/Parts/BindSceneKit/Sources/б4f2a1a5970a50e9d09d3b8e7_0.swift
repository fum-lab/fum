// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import SceneKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б4f2a1a5970a50e9d09d3b8e7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SceneKit.SCNAudioPlayer.audioNode(SCNAudioPlayer)", "AVFAudio.AVAudioNode?", "{ $0.audioNode } as @MainActor @Sendable (SCNAudioPlayer) -> AVFAudio.AVAudioNode?", { $0.audioNode } as @MainActor @Sendable (SCNAudioPlayer) -> AVFAudio.AVAudioNode?, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("SceneKit.SCNAudioPlayer.init(avAudioNode:AVFAudio.AVAudioNode)", "SCNAudioPlayer", "{ SCNAudioPlayer(avAudioNode: $0) } as @MainActor @Sendable (AVFAudio.AVAudioNode) -> SCNAudioPlayer", { SCNAudioPlayer(avAudioNode: $0) } as @MainActor @Sendable (AVFAudio.AVAudioNode) -> SCNAudioPlayer, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
#endif
