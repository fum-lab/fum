// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б742b3435dc252950141571fd_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppIntents.IntentFile.availableContentTypes(IntentFile)", "[UniformTypeIdentifiers.UTType]", "{ $0.availableContentTypes } as @Sendable (IntentFile) -> [UniformTypeIdentifiers.UTType]", { $0.availableContentTypes } as @Sendable (IntentFile) -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("AppIntents.IntentFile.data(IntentFile,UniformTypeIdentifiers.UTType) async throws", "Foundation.Data", "{ try await $0.data(contentType: $1) } as @Sendable (IntentFile, UniformTypeIdentifiers.UTType) async throws -> Foundation.Data", { try await $0.data(contentType: $1) } as @Sendable (IntentFile, UniformTypeIdentifiers.UTType) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"])
        добавить("AppIntents.IntentFile.init(data:Foundation.Data,filename:String,type:UniformTypeIdentifiers.UTType?)", "IntentFile", "{ IntentFile(data: $0, filename: $1, type: $2) } as @Sendable (Foundation.Data, String, UniformTypeIdentifiers.UTType?) -> IntentFile", { IntentFile(data: $0, filename: $1, type: $2) } as @Sendable (Foundation.Data, String, UniformTypeIdentifiers.UTType?) -> IntentFile, зависимости: ["UniformTypeIdentifiers"])
        добавить("AppIntents.IntentFile.init(fileURL:Foundation.URL,filename:String?,type:UniformTypeIdentifiers.UTType?)", "IntentFile", "{ IntentFile(fileURL: $0, filename: $1, type: $2) } as @Sendable (Foundation.URL, String?, UniformTypeIdentifiers.UTType?) -> IntentFile", { IntentFile(fileURL: $0, filename: $1, type: $2) } as @Sendable (Foundation.URL, String?, UniformTypeIdentifiers.UTType?) -> IntentFile, зависимости: ["UniformTypeIdentifiers"])
        добавить("AppIntents.IntentFile.type(IntentFile)", "UniformTypeIdentifiers.UTType?", "{ $0.type } as @Sendable (IntentFile) -> UniformTypeIdentifiers.UTType?", { $0.type } as @Sendable (IntentFile) -> UniformTypeIdentifiers.UTType?, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("AppIntents.IntentPerson.export(IntentPerson,Foundation.URL,UniformTypeIdentifiers.UTType?) async throws", "Foundation.URL", "{ try await $0.export(to: $1, contentType: $2) } as @Sendable (IntentPerson, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL", { try await $0.export(to: $1, contentType: $2) } as @Sendable (IntentPerson, Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> Foundation.URL, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("AppIntents.IntentPerson.exported(IntentPerson,UniformTypeIdentifiers.UTType?) async throws", "Foundation.Data", "{ try await $0.exported(as: $1) } as @Sendable (IntentPerson, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data", { try await $0.exported(as: $1) } as @Sendable (IntentPerson, UniformTypeIdentifiers.UTType?) async throws -> Foundation.Data, зависимости: ["UniformTypeIdentifiers"])
        добавить("AppIntents.IntentPerson.importedContentTypes(IntentPerson)", "[UniformTypeIdentifiers.UTType]", "{ $0.importedContentTypes() } as @Sendable (IntentPerson) -> [UniformTypeIdentifiers.UTType]", { $0.importedContentTypes() } as @Sendable (IntentPerson) -> [UniformTypeIdentifiers.UTType], зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("AppIntents.IntentPerson.init(importing:Foundation.Data,contentType:UniformTypeIdentifiers.UTType?) async throws", "IntentPerson", "{ try await IntentPerson(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> IntentPerson", { try await IntentPerson(importing: $0, contentType: $1) } as @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType?) async throws -> IntentPerson, зависимости: ["UniformTypeIdentifiers"])
        добавитьОжидание("AppIntents.IntentPerson.init(importing:Foundation.URL,contentType:UniformTypeIdentifiers.UTType?) async throws", "IntentPerson", "{ try await IntentPerson(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> IntentPerson", { try await IntentPerson(importing: $0, contentType: $1) } as @Sendable (Foundation.URL, UniformTypeIdentifiers.UTType?) async throws -> IntentPerson, зависимости: ["UniformTypeIdentifiers"])
    }
}
#endif
