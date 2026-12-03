// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreAudio
import CoreAudioTypes
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б75278a1df7c1451e97d9ec31_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreAudio.ManagedAudioChannelLayout.init(tag:CoreAudioTypes.AudioChannelLayoutTag)", "ManagedAudioChannelLayout", "{ ManagedAudioChannelLayout(tag: $0) } as @MainActor @Sendable (CoreAudioTypes.AudioChannelLayoutTag) -> ManagedAudioChannelLayout", { ManagedAudioChannelLayout(tag: $0) } as @MainActor @Sendable (CoreAudioTypes.AudioChannelLayoutTag) -> ManagedAudioChannelLayout, зависимости: ["CoreAudioTypes"], главныйАктор: true)
        добавить("CoreAudio.ManagedAudioChannelLayout.tag(ManagedAudioChannelLayout)", "CoreAudioTypes.AudioChannelLayoutTag", "{ $0.tag } as @MainActor @Sendable (ManagedAudioChannelLayout) -> CoreAudioTypes.AudioChannelLayoutTag", { $0.tag } as @MainActor @Sendable (ManagedAudioChannelLayout) -> CoreAudioTypes.AudioChannelLayoutTag, зависимости: ["CoreAudioTypes"], главныйАктор: true)
        добавитьИзменение("CoreAudio.ManagedAudioChannelLayout.tag(ManagedAudioChannelLayout,CoreAudioTypes.AudioChannelLayoutTag) set", "Void", "{ $0.tag = $1 } as @MainActor @Sendable (inout ManagedAudioChannelLayout, CoreAudioTypes.AudioChannelLayoutTag) -> Void", { $0.tag = $1 } as @MainActor @Sendable (inout ManagedAudioChannelLayout, CoreAudioTypes.AudioChannelLayoutTag) -> Void, зависимости: ["CoreAudioTypes"], главныйАктор: true)
    }
}
#endif
