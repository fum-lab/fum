// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CallKit
import Foundation

extension КаталогAPI {
    mutating func бad3909dbc5d5a4216aff57dd() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CallKit.CXSetTranslatingCallAction.fulfill(CXSetTranslatingCallAction,CXTranslationEngine)", "Void", "{ $0.fulfill(using: $1) } as @Sendable (CXSetTranslatingCallAction, CXTranslationEngine) -> Void", { $0.fulfill(using: $1) } as @Sendable (CXSetTranslatingCallAction, CXTranslationEngine) -> Void)
        добавить("CallKit.CXSetTranslatingCallAction.init(call:Foundation.UUID,isTranslating:Bool,localLanguage:String,remoteLanguage:String)", "CXSetTranslatingCallAction", "{ CXSetTranslatingCallAction(call: $0, isTranslating: $1, localLanguage: $2, remoteLanguage: $3) } as @Sendable (Foundation.UUID, Bool, String, String) -> CXSetTranslatingCallAction", { CXSetTranslatingCallAction(call: $0, isTranslating: $1, localLanguage: $2, remoteLanguage: $3) } as @Sendable (Foundation.UUID, Bool, String, String) -> CXSetTranslatingCallAction)
        добавить("CallKit.CXSetTranslatingCallAction.init(coder:Foundation.NSCoder)", "CXSetTranslatingCallAction?", "{ CXSetTranslatingCallAction(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CXSetTranslatingCallAction?", { CXSetTranslatingCallAction(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CXSetTranslatingCallAction?, главныйАктор: true)
        добавить("CallKit.CXSetTranslatingCallAction.isTranslating(CXSetTranslatingCallAction)", "Bool", "{ $0.isTranslating } as @Sendable (CXSetTranslatingCallAction) -> Bool", { $0.isTranslating } as @Sendable (CXSetTranslatingCallAction) -> Bool)
        добавить("CallKit.CXSetTranslatingCallAction.localLanguage(CXSetTranslatingCallAction)", "String", "{ $0.localLanguage } as @Sendable (CXSetTranslatingCallAction) -> String", { $0.localLanguage } as @Sendable (CXSetTranslatingCallAction) -> String)
        добавить("CallKit.CXSetTranslatingCallAction.remoteLanguage(CXSetTranslatingCallAction)", "String", "{ $0.remoteLanguage } as @Sendable (CXSetTranslatingCallAction) -> String", { $0.remoteLanguage } as @Sendable (CXSetTranslatingCallAction) -> String)
        добавить("CallKit.CXTranslationEngine.!=(CXTranslationEngine,CXTranslationEngine)", "Bool", "{ $0 != $1 } as @Sendable (CXTranslationEngine, CXTranslationEngine) -> Bool", { $0 != $1 } as @Sendable (CXTranslationEngine, CXTranslationEngine) -> Bool)
        добавить("CallKit.CXTranslationEngine.custom()", "CXTranslationEngine", "{ CXTranslationEngine.custom } as @Sendable () -> CXTranslationEngine", { CXTranslationEngine.custom } as @Sendable () -> CXTranslationEngine)
        добавить("CallKit.CXTranslationEngine.default()", "CXTranslationEngine", "{ CXTranslationEngine.`default` } as @Sendable () -> CXTranslationEngine", { CXTranslationEngine.`default` } as @Sendable () -> CXTranslationEngine)
        добавить("CallKit.CXTranslationEngine.hashValue(CXTranslationEngine)", "Int", "{ $0.hashValue } as @Sendable (CXTranslationEngine) -> Int", { $0.hashValue } as @Sendable (CXTranslationEngine) -> Int)
        добавить("CallKit.CXTranslationEngine.init(rawValue:Int)", "CXTranslationEngine?", "{ CXTranslationEngine(rawValue: $0) } as @Sendable (Int) -> CXTranslationEngine?", { CXTranslationEngine(rawValue: $0) } as @Sendable (Int) -> CXTranslationEngine?)
    }
}
