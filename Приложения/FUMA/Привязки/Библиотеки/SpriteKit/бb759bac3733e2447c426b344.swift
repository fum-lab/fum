// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFoundation
import Foundation
import SpriteKit

extension КаталогAPI {
    mutating func бb759bac3733e2447c426b344() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SKVideoNode.init(avPlayer:AVFoundation.AVPlayer)", "SKVideoNode", "{ SKVideoNode(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> SKVideoNode", { SKVideoNode(avPlayer: $0) } as @MainActor @Sendable (AVFoundation.AVPlayer) -> SKVideoNode, зависимости: ["AVFoundation"], главныйАктор: true)
    }
}
