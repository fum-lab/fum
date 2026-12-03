// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppleArchive
import Foundation
import System

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бae7451738c4bd7af769356a7_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("AppleArchive.ArchiveByteStream.fileStream(fd:System.FileDescriptor,automaticClose:Bool)", "ArchiveByteStream?", "{ ArchiveByteStream.fileStream(fd: $0, automaticClose: $1) } as @MainActor @Sendable (System.FileDescriptor, Bool) -> ArchiveByteStream?", { ArchiveByteStream.fileStream(fd: $0, automaticClose: $1) } as @MainActor @Sendable (System.FileDescriptor, Bool) -> ArchiveByteStream?, зависимости: ["System"], главныйАктор: true)
        добавить("AppleArchive.ArchiveHeader.EntryXATBlob.apply(ArchiveHeader.EntryXATBlob,System.FilePath,System.FilePath,ArchiveFlags) throws", "Void", "{ try $0.apply(directory: $1, path: $2, flags: $3) } as @MainActor @Sendable (ArchiveHeader.EntryXATBlob, System.FilePath, System.FilePath, ArchiveFlags) throws -> Void", { try $0.apply(directory: $1, path: $2, flags: $3) } as @MainActor @Sendable (ArchiveHeader.EntryXATBlob, System.FilePath, System.FilePath, ArchiveFlags) throws -> Void, зависимости: ["System"], главныйАктор: true)
        добавить("AppleArchive.ArchiveHeader.EntryXATBlob.init(directory:System.FilePath,path:System.FilePath,flags:ArchiveFlags)", "ArchiveHeader.EntryXATBlob?", "{ ArchiveHeader.EntryXATBlob(directory: $0, path: $1, flags: $2) } as @MainActor @Sendable (System.FilePath, System.FilePath, ArchiveFlags) -> ArchiveHeader.EntryXATBlob?", { ArchiveHeader.EntryXATBlob(directory: $0, path: $1, flags: $2) } as @MainActor @Sendable (System.FilePath, System.FilePath, ArchiveFlags) -> ArchiveHeader.EntryXATBlob?, зависимости: ["System"], главныйАктор: true)
        добавить("AppleArchive.ArchiveHeader.entryPath(ArchiveHeader)", "System.FilePath?", "{ $0.entryPath } as @MainActor @Sendable (ArchiveHeader) -> System.FilePath?", { $0.entryPath } as @MainActor @Sendable (ArchiveHeader) -> System.FilePath?, зависимости: ["System"], главныйАктор: true)
        добавить("AppleArchive.ArchiveHeader.init(keySet:ArchiveHeader.FieldKeySet,directory:System.FilePath,path:System.FilePath,flags:ArchiveFlags)", "ArchiveHeader?", "{ ArchiveHeader(keySet: $0, directory: $1, path: $2, flags: $3) } as @MainActor @Sendable (ArchiveHeader.FieldKeySet, System.FilePath, System.FilePath, ArchiveFlags) -> ArchiveHeader?", { ArchiveHeader(keySet: $0, directory: $1, path: $2, flags: $3) } as @MainActor @Sendable (ArchiveHeader.FieldKeySet, System.FilePath, System.FilePath, ArchiveFlags) -> ArchiveHeader?, зависимости: ["System"], главныйАктор: true)
    }
}
#endif
