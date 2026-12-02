// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import NetworkExtension
import ObjectiveC

extension КаталогAPI {
    mutating func б136194ab3ec1ca775bb7f87b() {
        часть0()
    }

    private mutating func часть0() {
        добавить("NetworkExtension.NEFilterControlProvider.remediationMap(NEFilterControlProvider)", "[String : [String : ObjectiveC.NSObject]]?", "{ $0.remediationMap } as @MainActor @Sendable (NEFilterControlProvider) -> [String : [String : ObjectiveC.NSObject]]?", { $0.remediationMap } as @MainActor @Sendable (NEFilterControlProvider) -> [String : [String : ObjectiveC.NSObject]]?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавитьИзменение("NetworkExtension.NEFilterControlProvider.remediationMap(NEFilterControlProvider,[String : [String : ObjectiveC.NSObject]]?) set", "Void", "{ $0.remediationMap = $1 } as @MainActor @Sendable (inout NEFilterControlProvider, [String : [String : ObjectiveC.NSObject]]?) -> Void", { $0.remediationMap = $1 } as @MainActor @Sendable (inout NEFilterControlProvider, [String : [String : ObjectiveC.NSObject]]?) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
