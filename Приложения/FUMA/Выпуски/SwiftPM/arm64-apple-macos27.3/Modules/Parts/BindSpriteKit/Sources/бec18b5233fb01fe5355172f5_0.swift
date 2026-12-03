// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import SpriteKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бec18b5233fb01fe5355172f5_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SpriteKit.SpriteView.DebugOptions.!=(SpriteView.DebugOptions,SpriteView.DebugOptions)", "Bool", "{ $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool", { $0 != $1 } as @Sendable (SpriteView.DebugOptions, SpriteView.DebugOptions) -> Bool, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.DebugOptions.formIntersection(SpriteView.DebugOptions,SpriteView.DebugOptions) mutating", "Void", "{ $0.formIntersection($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void", { $0.formIntersection($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.DebugOptions.formSymmetricDifference(SpriteView.DebugOptions,SpriteView.DebugOptions) mutating", "Void", "{ $0.formSymmetricDifference($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void", { $0.formSymmetricDifference($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.DebugOptions.formUnion(SpriteView.DebugOptions,SpriteView.DebugOptions) mutating", "Void", "{ $0.formUnion($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void", { $0.formUnion($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.DebugOptions.subtract(SpriteView.DebugOptions,SpriteView.DebugOptions) mutating", "Void", "{ $0.subtract($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void", { $0.subtract($1) } as @Sendable (inout SpriteView.DebugOptions, SpriteView.DebugOptions) -> Void, зависимости: ["SwiftUI"])
        добавить("SpriteKit.SpriteView.Options.!=(SpriteView.Options,SpriteView.Options)", "Bool", "{ $0 != $1 } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool", { $0 != $1 } as @Sendable (SpriteView.Options, SpriteView.Options) -> Bool, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.Options.formIntersection(SpriteView.Options,SpriteView.Options) mutating", "Void", "{ $0.formIntersection($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void", { $0.formIntersection($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.Options.formSymmetricDifference(SpriteView.Options,SpriteView.Options) mutating", "Void", "{ $0.formSymmetricDifference($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void", { $0.formSymmetricDifference($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.Options.formUnion(SpriteView.Options,SpriteView.Options) mutating", "Void", "{ $0.formUnion($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void", { $0.formUnion($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void, зависимости: ["SwiftUI"])
        добавитьИзменение("SpriteKit.SpriteView.Options.subtract(SpriteView.Options,SpriteView.Options) mutating", "Void", "{ $0.subtract($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void", { $0.subtract($1) } as @Sendable (inout SpriteView.Options, SpriteView.Options) -> Void, зависимости: ["SwiftUI"])
    }
}
#endif
