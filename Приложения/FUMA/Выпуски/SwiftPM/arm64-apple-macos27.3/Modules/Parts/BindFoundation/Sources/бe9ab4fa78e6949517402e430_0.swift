// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ObjectiveC

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бe9ab4fa78e6949517402e430_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.NSObject.attributeKeys(ObjectiveC.NSObject)", "[String]", "{ $0.attributeKeys } as @MainActor @Sendable (ObjectiveC.NSObject) -> [String]", { $0.attributeKeys } as @MainActor @Sendable (ObjectiveC.NSObject) -> [String], зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.className(ObjectiveC.NSObject)", "String", "{ $0.className } as @MainActor @Sendable (ObjectiveC.NSObject) -> String", { $0.className } as @MainActor @Sendable (ObjectiveC.NSObject) -> String, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.inverse(ObjectiveC.NSObject,String)", "String?", "{ $0.inverse(forRelationshipKey: $1) } as @MainActor @Sendable (ObjectiveC.NSObject, String) -> String?", { $0.inverse(forRelationshipKey: $1) } as @MainActor @Sendable (ObjectiveC.NSObject, String) -> String?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.isCaseInsensitiveLike(ObjectiveC.NSObject,String)", "Bool", "{ $0.isCaseInsensitiveLike($1) } as @MainActor @Sendable (ObjectiveC.NSObject, String) -> Bool", { $0.isCaseInsensitiveLike($1) } as @MainActor @Sendable (ObjectiveC.NSObject, String) -> Bool, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.isLike(ObjectiveC.NSObject,String)", "Bool", "{ $0.isLike($1) } as @MainActor @Sendable (ObjectiveC.NSObject, String) -> Bool", { $0.isLike($1) } as @MainActor @Sendable (ObjectiveC.NSObject, String) -> Bool, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.removeValue(ObjectiveC.NSObject,Int,String)", "Void", "{ $0.removeValue(at: $1, fromPropertyWithKey: $2) } as @MainActor @Sendable (ObjectiveC.NSObject, Int, String) -> Void", { $0.removeValue(at: $1, fromPropertyWithKey: $2) } as @MainActor @Sendable (ObjectiveC.NSObject, Int, String) -> Void, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.toManyRelationshipKeys(ObjectiveC.NSObject)", "[String]", "{ $0.toManyRelationshipKeys } as @MainActor @Sendable (ObjectiveC.NSObject) -> [String]", { $0.toManyRelationshipKeys } as @MainActor @Sendable (ObjectiveC.NSObject) -> [String], зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSObject.toOneRelationshipKeys(ObjectiveC.NSObject)", "[String]", "{ $0.toOneRelationshipKeys } as @MainActor @Sendable (ObjectiveC.NSObject) -> [String]", { $0.toOneRelationshipKeys } as @MainActor @Sendable (ObjectiveC.NSObject) -> [String], зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSProtocolChecker.init(target:ObjectiveC.NSObject,protocol:ObjectiveC.Protocol)", "NSProtocolChecker", "{ NSProtocolChecker(target: $0, protocol: $1) } as @MainActor @Sendable (ObjectiveC.NSObject, ObjectiveC.`Protocol`) -> NSProtocolChecker", { NSProtocolChecker(target: $0, protocol: $1) } as @MainActor @Sendable (ObjectiveC.NSObject, ObjectiveC.`Protocol`) -> NSProtocolChecker, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSProtocolChecker.protocol(NSProtocolChecker)", "ObjectiveC.Protocol", "{ $0.protocol } as @MainActor @Sendable (NSProtocolChecker) -> ObjectiveC.`Protocol`", { $0.protocol } as @MainActor @Sendable (NSProtocolChecker) -> ObjectiveC.`Protocol`, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSProtocolChecker.target(NSProtocolChecker)", "ObjectiveC.NSObject?", "{ $0.target } as @MainActor @Sendable (NSProtocolChecker) -> ObjectiveC.NSObject?", { $0.target } as @MainActor @Sendable (NSProtocolChecker) -> ObjectiveC.NSObject?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSScriptClassDescription.selector(NSScriptClassDescription,NSScriptCommandDescription)", "ObjectiveC.Selector?", "{ $0.selector(forCommand: $1) } as @MainActor @Sendable (NSScriptClassDescription, NSScriptCommandDescription) -> ObjectiveC.Selector?", { $0.selector(forCommand: $1) } as @MainActor @Sendable (NSScriptClassDescription, NSScriptCommandDescription) -> ObjectiveC.Selector?, зависимости: ["ObjectiveC"], главныйАктор: true)
        добавить("Foundation.NSScriptCommandDescription.createCommandInstance(NSScriptCommandDescription,ObjectiveC.NSZone?)", "NSScriptCommand", "{ $0.createCommandInstance(with: $1) } as @MainActor @Sendable (NSScriptCommandDescription, ObjectiveC.NSZone?) -> NSScriptCommand", { $0.createCommandInstance(with: $1) } as @MainActor @Sendable (NSScriptCommandDescription, ObjectiveC.NSZone?) -> NSScriptCommand, зависимости: ["ObjectiveC"], главныйАктор: true)
    }
}
#endif
