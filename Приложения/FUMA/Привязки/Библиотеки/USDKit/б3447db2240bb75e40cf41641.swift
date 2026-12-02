// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import USDKit
import UniformTypeIdentifiers

extension КаталогAPI {
    mutating func б3447db2240bb75e40cf41641() {
        часть0()
    }

    private mutating func часть0() {
        добавить("USDKit.USDStage.init(Foundation.Data,type:UniformTypeIdentifiers.UTType,loadingPayloads:USDStage.InitialLoadRule) throws", "USDStage", "{ try USDStage($0, type: $1, loadingPayloads: $2) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType, USDStage.InitialLoadRule) throws -> USDStage", { try USDStage($0, type: $1, loadingPayloads: $2) } as @MainActor @Sendable (Foundation.Data, UniformTypeIdentifiers.UTType, USDStage.InitialLoadRule) throws -> USDStage, зависимости: ["UniformTypeIdentifiers"], главныйАктор: true)
    }
}
