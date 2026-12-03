// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import SpriteKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бb759bac3733e2447c426b344_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKVideoNode.init(avPlayer:AVFoundation.AVPlayer)", "SKVideoNode", "{ SKVideoNode(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> SKVideoNode", { SKVideoNode(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> SKVideoNode, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
#endif
