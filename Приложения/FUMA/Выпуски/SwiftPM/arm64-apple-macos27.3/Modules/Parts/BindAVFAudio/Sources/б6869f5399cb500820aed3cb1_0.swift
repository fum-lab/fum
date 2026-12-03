// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AVFAudio
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6869f5399cb500820aed3cb1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AVFAudio.AVAudioEnvironmentNode.isListenerHeadTrackingEnabled(AVAudioEnvironmentNode)", "Bool", "{ $0.isListenerHeadTrackingEnabled } as @Sendable (AVAudioEnvironmentNode) -> Bool", { $0.isListenerHeadTrackingEnabled } as @Sendable (AVAudioEnvironmentNode) -> Bool)
        добавитьИзменение("AVFAudio.AVAudioEnvironmentNode.isListenerHeadTrackingEnabled(AVAudioEnvironmentNode,Bool) set", "Void", "{ $0.isListenerHeadTrackingEnabled = $1 } as @Sendable (inout AVAudioEnvironmentNode, Bool) -> Void", { $0.isListenerHeadTrackingEnabled = $1 } as @Sendable (inout AVAudioEnvironmentNode, Bool) -> Void)
    }
}
#endif
