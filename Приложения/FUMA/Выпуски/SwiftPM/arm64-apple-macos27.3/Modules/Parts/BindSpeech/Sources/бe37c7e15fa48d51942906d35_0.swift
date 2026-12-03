// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreVideo
import Foundation
import Speech

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe37c7e15fa48d51942906d35_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Speech.AnalysisContext.ContextualStringsTag.rawAttachmentValueRepresentation(AnalysisContext.ContextualStringsTag)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AnalysisContext.ContextualStringsTag) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AnalysisContext.ContextualStringsTag) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Speech.AnalysisContext.UserDataTag.rawAttachmentValueRepresentation(AnalysisContext.UserDataTag)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AnalysisContext.UserDataTag) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (AnalysisContext.UserDataTag) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Speech.SFSpeechError.Code.rawAttachmentValueRepresentation(SFSpeechError.Code)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechError.Code) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SFSpeechError.Code) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
        добавить("Speech.SpeechDetector.SensitivityLevel.rawAttachmentValueRepresentation(SpeechDetector.SensitivityLevel)", "CoreVideo.CVAttachmentRawValue", "{ $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SpeechDetector.SensitivityLevel) -> CoreVideo.CVAttachmentRawValue", { $0.rawAttachmentValueRepresentation } as @MainActor @Sendable (SpeechDetector.SensitivityLevel) -> CoreVideo.CVAttachmentRawValue, зависимости: ["CoreVideo"], главныйАктор: true)
    }
}
#endif
