// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import RealityKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func дополнение_ShaderGraph_1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ShaderGraph.ShaderGraph.Value.cgColor3(CoreGraphics.CGColor)", "ShaderGraph.Value", "{ ShaderGraph.Value.cgColor3($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value", { ShaderGraph.Value.cgColor3($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value, импорт: "RealityKit", зависимости: ["CoreGraphics"])
        добавить("ShaderGraph.ShaderGraph.Value.cgColor4(CoreGraphics.CGColor)", "ShaderGraph.Value", "{ ShaderGraph.Value.cgColor4($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value", { ShaderGraph.Value.cgColor4($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value, импорт: "RealityKit", зависимости: ["CoreGraphics"])
    }
}
#endif
