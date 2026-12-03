// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import ScriptingBridge

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б30dc8601cab22c93a23e64df_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ScriptingBridge.SBApplication.activate(SBApplication)", "Void", "{ $0.activate() } as @MainActor @Sendable (SBApplication) -> Void", { $0.activate() } as @MainActor @Sendable (SBApplication) -> Void, главныйАктор: true)
        добавить("ScriptingBridge.SBApplication.init(bundleIdentifier:String)", "SBApplication?", "{ SBApplication(bundleIdentifier: $0) } as @MainActor @Sendable (String) -> SBApplication?", { SBApplication(bundleIdentifier: $0) } as @MainActor @Sendable (String) -> SBApplication?, главныйАктор: true)
        добавить("ScriptingBridge.SBApplication.init(url:Foundation.URL)", "SBApplication?", "{ SBApplication(url: $0) } as @MainActor @Sendable (Foundation.URL) -> SBApplication?", { SBApplication(url: $0) } as @MainActor @Sendable (Foundation.URL) -> SBApplication?, главныйАктор: true)
        добавить("ScriptingBridge.SBApplication.isRunning(SBApplication)", "Bool", "{ $0.isRunning } as @MainActor @Sendable (SBApplication) -> Bool", { $0.isRunning } as @MainActor @Sendable (SBApplication) -> Bool, главныйАктор: true)
        добавить("ScriptingBridge.SBApplication.timeout(SBApplication)", "Int", "{ $0.timeout } as @MainActor @Sendable (SBApplication) -> Int", { $0.timeout } as @MainActor @Sendable (SBApplication) -> Int, главныйАктор: true)
        добавитьИзменение("ScriptingBridge.SBApplication.timeout(SBApplication,Int) set", "Void", "{ $0.timeout = $1 } as @MainActor @Sendable (inout SBApplication, Int) -> Void", { $0.timeout = $1 } as @MainActor @Sendable (inout SBApplication, Int) -> Void, главныйАктор: true)
        добавить("ScriptingBridge.SBObject.init()", "SBObject", "{ SBObject() } as @MainActor @Sendable () -> SBObject", { SBObject() } as @MainActor @Sendable () -> SBObject, главныйАктор: true)
        добавить("ScriptingBridge.SBObject.init(coder:Foundation.NSCoder)", "SBObject?", "{ SBObject(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> SBObject?", { SBObject(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> SBObject?, главныйАктор: true)
    }
}
#endif
