// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6ae5ed07e177757b7d3e1383_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKAudioNode.avAudioNode(SKAudioNode)", "AVFAudio.AVAudioNode?", "{ $0.avAudioNode } as @MainActor @Sendable (SKAudioNode) -> AVFAudio.AVAudioNode?", { $0.avAudioNode } as @MainActor @Sendable (SKAudioNode) -> AVFAudio.AVAudioNode?, зависимости: ["AVFAudio"], главныйАктор: true)
        добавитьИзменение("SpriteKit.SKAudioNode.avAudioNode(SKAudioNode,AVFAudio.AVAudioNode?) set", "Void", "{ $0.avAudioNode = $1 } as @MainActor @Sendable (inout SKAudioNode, AVFAudio.AVAudioNode?) -> Void", { $0.avAudioNode = $1 } as @MainActor @Sendable (inout SKAudioNode, AVFAudio.AVAudioNode?) -> Void, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("SpriteKit.SKAudioNode.init(avAudioNode:AVFAudio.AVAudioNode?)", "SKAudioNode", "{ SKAudioNode(avAudioNode: $0) } as @MainActor @Sendable (AVFAudio.AVAudioNode?) -> SKAudioNode", { SKAudioNode(avAudioNode: $0) } as @MainActor @Sendable (AVFAudio.AVAudioNode?) -> SKAudioNode, зависимости: ["AVFAudio"], главныйАктор: true)
        добавить("SpriteKit.SKScene.audioEngine(SKScene)", "AVFAudio.AVAudioEngine", "{ $0.audioEngine } as @MainActor @Sendable (SKScene) -> AVFAudio.AVAudioEngine", { $0.audioEngine } as @MainActor @Sendable (SKScene) -> AVFAudio.AVAudioEngine, зависимости: ["AVFAudio"], главныйАктор: true)
    }
}
#endif
