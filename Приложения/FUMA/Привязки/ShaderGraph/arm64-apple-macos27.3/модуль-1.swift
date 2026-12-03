// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreGraphics
import Foundation
import RealityKit

extension КаталогAPI {
    mutating func модуль1() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ShaderGraph.ShaderGraph.Value.cgColor3(CoreGraphics.CGColor)", "ShaderGraph.Value", "{ ShaderGraph.Value.cgColor3($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value", { ShaderGraph.Value.cgColor3($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value, импорт: "RealityKit", зависимости: ["CoreGraphics"])
        добавить("ShaderGraph.ShaderGraph.Value.cgColor4(CoreGraphics.CGColor)", "ShaderGraph.Value", "{ ShaderGraph.Value.cgColor4($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value", { ShaderGraph.Value.cgColor4($0) } as @Sendable (CoreGraphics.CGColor) -> ShaderGraph.Value, импорт: "RealityKit", зависимости: ["CoreGraphics"])
    }
}
