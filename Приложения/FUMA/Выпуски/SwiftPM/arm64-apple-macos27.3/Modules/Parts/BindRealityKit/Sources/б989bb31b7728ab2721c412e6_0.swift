// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import RealityKit
import SwiftUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б989bb31b7728ab2721c412e6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("RealityKit.MeshResource.ShapeExtrusionOptions.chamferProfile(RealityKit.MeshResource.ShapeExtrusionOptions)", "SwiftUI.Path?", "{ $0.chamferProfile } as @Sendable (RealityKit.MeshResource.ShapeExtrusionOptions) -> SwiftUI.Path?", { $0.chamferProfile } as @Sendable (RealityKit.MeshResource.ShapeExtrusionOptions) -> SwiftUI.Path?, зависимости: ["SwiftUI"])
        добавитьИзменение("RealityKit.MeshResource.ShapeExtrusionOptions.chamferProfile(RealityKit.MeshResource.ShapeExtrusionOptions,SwiftUI.Path?) set", "Void", "{ $0.chamferProfile = $1 } as @Sendable (inout RealityKit.MeshResource.ShapeExtrusionOptions, SwiftUI.Path?) -> Void", { $0.chamferProfile = $1 } as @Sendable (inout RealityKit.MeshResource.ShapeExtrusionOptions, SwiftUI.Path?) -> Void, зависимости: ["SwiftUI"])
        добавить("RealityKit.RealityViewEntityCollection.count(RealityViewEntityCollection)", "Int", "{ $0.count } as @MainActor @Sendable (RealityViewEntityCollection) -> Int", { $0.count } as @MainActor @Sendable (RealityViewEntityCollection) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewEntityCollection.endIndex(RealityViewEntityCollection)", "Int", "{ $0.endIndex } as @MainActor @Sendable (RealityViewEntityCollection) -> Int", { $0.endIndex } as @MainActor @Sendable (RealityViewEntityCollection) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewEntityCollection.index(RealityViewEntityCollection,Int)", "Int", "{ $0.index(after: $1) } as @MainActor @Sendable (RealityViewEntityCollection, Int) -> Int", { $0.index(after: $1) } as @MainActor @Sendable (RealityViewEntityCollection, Int) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewEntityCollection.isEmpty(RealityViewEntityCollection)", "Bool", "{ $0.isEmpty } as @MainActor @Sendable (RealityViewEntityCollection) -> Bool", { $0.isEmpty } as @MainActor @Sendable (RealityViewEntityCollection) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавитьИзменение("RealityKit.RealityViewEntityCollection.remove(RealityViewEntityCollection,Int) mutating", "Void", "{ $0.remove(at: $1) } as @MainActor @Sendable (inout RealityViewEntityCollection, Int) -> Void", { $0.remove(at: $1) } as @MainActor @Sendable (inout RealityViewEntityCollection, Int) -> Void, зависимости: ["SwiftUI"], главныйАктор: true)
        добавитьИзменение("RealityKit.RealityViewEntityCollection.removeAll(RealityViewEntityCollection) mutating", "Void", "{ $0.removeAll() } as @MainActor @Sendable (inout RealityViewEntityCollection) -> Void", { $0.removeAll() } as @MainActor @Sendable (inout RealityViewEntityCollection) -> Void, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewEntityCollection.startIndex(RealityViewEntityCollection)", "Int", "{ $0.startIndex } as @MainActor @Sendable (RealityViewEntityCollection) -> Int", { $0.startIndex } as @MainActor @Sendable (RealityViewEntityCollection) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewEntityCollection.underestimatedCount(RealityViewEntityCollection)", "Int", "{ $0.underestimatedCount } as @MainActor @Sendable (RealityViewEntityCollection) -> Int", { $0.underestimatedCount } as @MainActor @Sendable (RealityViewEntityCollection) -> Int, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewLayoutOption.!=(RealityViewLayoutOption,RealityViewLayoutOption)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (RealityViewLayoutOption, RealityViewLayoutOption) -> Bool", { $0 != $1 } as @MainActor @Sendable (RealityViewLayoutOption, RealityViewLayoutOption) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewLayoutOption.==(RealityViewLayoutOption,RealityViewLayoutOption)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (RealityViewLayoutOption, RealityViewLayoutOption) -> Bool", { $0 == $1 } as @MainActor @Sendable (RealityViewLayoutOption, RealityViewLayoutOption) -> Bool, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewLayoutOption.centered()", "RealityViewLayoutOption", "{ RealityViewLayoutOption.centered } as @MainActor @Sendable () -> RealityViewLayoutOption", { RealityViewLayoutOption.centered } as @MainActor @Sendable () -> RealityViewLayoutOption, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewLayoutOption.fixedSize()", "RealityViewLayoutOption", "{ RealityViewLayoutOption.fixedSize } as @MainActor @Sendable () -> RealityViewLayoutOption", { RealityViewLayoutOption.fixedSize } as @MainActor @Sendable () -> RealityViewLayoutOption, зависимости: ["SwiftUI"], главныйАктор: true)
        добавить("RealityKit.RealityViewLayoutOption.flexible()", "RealityViewLayoutOption", "{ RealityViewLayoutOption.flexible } as @MainActor @Sendable () -> RealityViewLayoutOption", { RealityViewLayoutOption.flexible } as @MainActor @Sendable () -> RealityViewLayoutOption, зависимости: ["SwiftUI"], главныйАктор: true)
    }
}
#endif
