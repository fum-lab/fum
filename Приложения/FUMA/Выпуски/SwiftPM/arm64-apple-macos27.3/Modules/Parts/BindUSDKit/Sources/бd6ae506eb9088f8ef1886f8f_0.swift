// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import System
import USDKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd6ae506eb9088f8ef1886f8f_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("USDKit.USDLayer.export(USDLayer,System.FilePath) throws", "Void", "{ try $0.export(to: $1) } as @MainActor @Sendable (USDLayer, System.FilePath) throws -> Void", { try $0.export(to: $1) } as @MainActor @Sendable (USDLayer, System.FilePath) throws -> Void, зависимости: ["System"], главныйАктор: true)
        добавить("USDKit.USDLayer.importContents(USDLayer,System.FilePath) throws", "Void", "{ try $0.importContents(from: $1) } as @MainActor @Sendable (USDLayer, System.FilePath) throws -> Void", { try $0.importContents(from: $1) } as @MainActor @Sendable (USDLayer, System.FilePath) throws -> Void, зависимости: ["System"], главныйАктор: true)
        добавить("USDKit.USDLayer.resolvedPath(USDLayer)", "System.FilePath?", "{ $0.resolvedPath } as @MainActor @Sendable (USDLayer) -> System.FilePath?", { $0.resolvedPath } as @MainActor @Sendable (USDLayer) -> System.FilePath?, зависимости: ["System"], главныйАктор: true)
        добавить("USDKit.USDStage.exportFlattened(USDStage,System.FilePath) throws", "Void", "{ try $0.exportFlattened(to: $1) } as @MainActor @Sendable (USDStage, System.FilePath) throws -> Void", { try $0.exportFlattened(to: $1) } as @MainActor @Sendable (USDStage, System.FilePath) throws -> Void, зависимости: ["System"], главныйАктор: true)
        добавить("USDKit.USDStage.exportPackage(USDStage,System.FilePath,USDStage.ExportOptions) throws", "Void", "{ try $0.exportPackage(to: $1, options: $2) } as @MainActor @Sendable (USDStage, System.FilePath, USDStage.ExportOptions) throws -> Void", { try $0.exportPackage(to: $1, options: $2) } as @MainActor @Sendable (USDStage, System.FilePath, USDStage.ExportOptions) throws -> Void, зависимости: ["System"], главныйАктор: true)
        добавить("USDKit.USDStage.open(System.FilePath,sessionLayer:USDLayer?,options:USDStage.OpenOptions) throws", "USDStage", "{ try USDStage.open($0, sessionLayer: $1, options: $2) } as @MainActor @Sendable (System.FilePath, USDLayer?, USDStage.OpenOptions) throws -> USDStage", { try USDStage.open($0, sessionLayer: $1, options: $2) } as @MainActor @Sendable (System.FilePath, USDLayer?, USDStage.OpenOptions) throws -> USDStage, зависимости: ["System"], главныйАктор: true)
    }
}
#endif
