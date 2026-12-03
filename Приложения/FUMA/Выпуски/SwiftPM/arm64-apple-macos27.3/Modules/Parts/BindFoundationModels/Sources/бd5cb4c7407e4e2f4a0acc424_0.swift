// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationModels
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd5cb4c7407e4e2f4a0acc424_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationModels.LanguageModelExecutorGenerationChannel.DataEntry.Action.update(contentType:UniformTypeIdentifiers.UTType,content:Foundation.Data,metadata:GeneratedContent)", "LanguageModelExecutorGenerationChannel.DataEntry.Action", "{ LanguageModelExecutorGenerationChannel.DataEntry.Action.update(contentType: $0, content: $1, metadata: $2) } as @Sendable (UniformTypeIdentifiers.UTType, Foundation.Data, GeneratedContent) -> LanguageModelExecutorGenerationChannel.DataEntry.Action", { LanguageModelExecutorGenerationChannel.DataEntry.Action.update(contentType: $0, content: $1, metadata: $2) } as @Sendable (UniformTypeIdentifiers.UTType, Foundation.Data, GeneratedContent) -> LanguageModelExecutorGenerationChannel.DataEntry.Action, зависимости: ["UniformTypeIdentifiers"])
        добавить("FoundationModels.LanguageModelExecutorGenerationChannel.DataEntry.Update.contentType(LanguageModelExecutorGenerationChannel.DataEntry.Update)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (LanguageModelExecutorGenerationChannel.DataEntry.Update) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (LanguageModelExecutorGenerationChannel.DataEntry.Update) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("FoundationModels.Transcript.DataAttachment.contentType(Transcript.DataAttachment)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (Transcript.DataAttachment) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (Transcript.DataAttachment) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("FoundationModels.Transcript.DataAttachment.init(contentType:UniformTypeIdentifiers.UTType,content:Foundation.Data,metadata:GeneratedContent)", "Transcript.DataAttachment", "{ Transcript.DataAttachment(contentType: $0, content: $1, metadata: $2) } as @Sendable (UniformTypeIdentifiers.UTType, Foundation.Data, GeneratedContent) -> Transcript.DataAttachment", { Transcript.DataAttachment(contentType: $0, content: $1, metadata: $2) } as @Sendable (UniformTypeIdentifiers.UTType, Foundation.Data, GeneratedContent) -> Transcript.DataAttachment, зависимости: ["UniformTypeIdentifiers"])
        добавить("FoundationModels.Transcript.DataEntry.contentType(Transcript.DataEntry)", "UniformTypeIdentifiers.UTType", "{ $0.contentType } as @Sendable (Transcript.DataEntry) -> UniformTypeIdentifiers.UTType", { $0.contentType } as @Sendable (Transcript.DataEntry) -> UniformTypeIdentifiers.UTType, зависимости: ["UniformTypeIdentifiers"])
        добавить("FoundationModels.Transcript.DataEntry.init(id:String,contentType:UniformTypeIdentifiers.UTType,content:Foundation.Data,metadata:GeneratedContent)", "Transcript.DataEntry", "{ Transcript.DataEntry(id: $0, contentType: $1, content: $2, metadata: $3) } as @Sendable (String, UniformTypeIdentifiers.UTType, Foundation.Data, GeneratedContent) -> Transcript.DataEntry", { Transcript.DataEntry(id: $0, contentType: $1, content: $2, metadata: $3) } as @Sendable (String, UniformTypeIdentifiers.UTType, Foundation.Data, GeneratedContent) -> Transcript.DataEntry, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
