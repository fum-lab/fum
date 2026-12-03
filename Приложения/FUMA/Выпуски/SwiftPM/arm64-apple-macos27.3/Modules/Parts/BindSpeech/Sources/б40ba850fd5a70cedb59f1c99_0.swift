// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import Speech

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б40ba850fd5a70cedb59f1c99_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.SFSpeechRecognitionTaskHint.rawAttachmentValueRepresentation(SFSpeechRecognitionTaskHint)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechRecognitionTaskHint) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechRecognitionTaskHint) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Speech.SFSpeechRecognitionTaskState.rawAttachmentValueRepresentation(SFSpeechRecognitionTaskState)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechRecognitionTaskState) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechRecognitionTaskState) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Speech.SFSpeechRecognizerAuthorizationStatus.rawAttachmentValueRepresentation(SFSpeechRecognizerAuthorizationStatus)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechRecognizerAuthorizationStatus) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechRecognizerAuthorizationStatus) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
