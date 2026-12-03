// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ObjectiveC
import WebKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe947acb1e80ca68bea540c3a_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("WebKit.NSObject.finalizeForWebScript(ObjectiveC.NSObject)", "Void", "{ $0.finalizeForWebScript() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void", { $0.finalizeForWebScript() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("WebKit.NSObject.webPlugInDestroy(ObjectiveC.NSObject)", "Void", "{ $0.webPlugInDestroy() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void", { $0.webPlugInDestroy() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("WebKit.NSObject.webPlugInInitialize(ObjectiveC.NSObject)", "Void", "{ $0.webPlugInInitialize() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void", { $0.webPlugInInitialize() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("WebKit.NSObject.webPlugInMainResourceDidFinishLoading(ObjectiveC.NSObject)", "Void", "{ $0.webPlugInMainResourceDidFinishLoading() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void", { $0.webPlugInMainResourceDidFinishLoading() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("WebKit.NSObject.webPlugInSetIsSelected(ObjectiveC.NSObject,Bool)", "Void", "{ $0.webPlugInSetIsSelected($1) } as @MainActor @Sendable (ObjectiveC.NSObject, Bool) -> Void", { $0.webPlugInSetIsSelected($1) } as @MainActor @Sendable (ObjectiveC.NSObject, Bool) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("WebKit.NSObject.webPlugInStart(ObjectiveC.NSObject)", "Void", "{ $0.webPlugInStart() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void", { $0.webPlugInStart() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("WebKit.NSObject.webPlugInStop(ObjectiveC.NSObject)", "Void", "{ $0.webPlugInStop() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void", { $0.webPlugInStop() } as @MainActor @Sendable (ObjectiveC.NSObject) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
