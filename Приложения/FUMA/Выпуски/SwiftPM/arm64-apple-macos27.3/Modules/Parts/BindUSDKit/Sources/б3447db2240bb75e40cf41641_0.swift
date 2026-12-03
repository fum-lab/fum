// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import USDKit
import UniformTypeIdentifiers

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б3447db2240bb75e40cf41641_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("USDKit.USDStage.init(Foundation.Data,type:UniformTypeIdentifiers.UTType,loadingPayloads:USDStage.InitialLoadRule) throws", "USDStage", "{ try USDStage($0, type: $1, loadingPayloads: $2) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType, USDStage.InitialLoadRule) throws -> USDStage", { try USDStage($0, type: $1, loadingPayloads: $2) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType, USDStage.InitialLoadRule) throws -> USDStage, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
#endif
