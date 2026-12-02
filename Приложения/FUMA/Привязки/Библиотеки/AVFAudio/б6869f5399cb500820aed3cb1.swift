// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation

extension КаталогAPI {
    mutating func б6869f5399cb500820aed3cb1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioEnvironmentNode.isListenerHeadTrackingEnabled(AVAudioEnvironmentNode)", "Bool", "{ $0.isListenerHeadTrackingEnabled } as @Sendable (AVAudioEnvironmentNode) -> Bool", { $0.isListenerHeadTrackingEnabled } as @Sendable (AVAudioEnvironmentNode) -> Bool)
        добавитьИзменение("AVFAudio.AVAudioEnvironmentNode.isListenerHeadTrackingEnabled(AVAudioEnvironmentNode,Bool) set", "Void", "{ $0.isListenerHeadTrackingEnabled = $1 } as @Sendable (inout AVAudioEnvironmentNode, Bool) -> Void", { $0.isListenerHeadTrackingEnabled = $1 } as @Sendable (inout AVAudioEnvironmentNode, Bool) -> Void)
    }
}
