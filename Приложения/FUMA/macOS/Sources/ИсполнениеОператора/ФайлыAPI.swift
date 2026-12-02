// @generated файлы.sh | Правьте выпуск SDK или сценарий генерации.
import Foundation
extension КаталогAPI {
    mutating func подключитьФайлы() {
        добавить("Foundation.FileManager.contentsOfDirectory(FileManager,String) throws", "[String]", "{ try $0.contentsOfDirectory(atPath: $1) } as @MainActor @Sendable (FileManager, String) throws -> [String]", { try $0.contentsOfDirectory(atPath: $1) } as @MainActor @Sendable (FileManager, String) throws -> [String], главныйАктор: true)
        добавить("Foundation.FileManager.default()", "FileManager", "{ FileManager.default } as @MainActor @Sendable () -> FileManager", { FileManager.default } as @MainActor @Sendable () -> FileManager, главныйАктор: true)
        добавить("Foundation.FileManager.fileExists(FileManager,String)", "Bool", "{ $0.fileExists(atPath: $1) } as @MainActor @Sendable (FileManager, String) -> Bool", { $0.fileExists(atPath: $1) } as @MainActor @Sendable (FileManager, String) -> Bool, главныйАктор: true)
    }
}
