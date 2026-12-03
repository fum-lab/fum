// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import PreferencePanes

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б6b3cc6c5079555c4a3a0423c_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PreferencePanes.NSPrefPaneHelpMenuAnchorKey() get", "String", "{ PreferencePanes.NSPrefPaneHelpMenuAnchorKey } as @Sendable () -> String", { PreferencePanes.NSPrefPaneHelpMenuAnchorKey } as @Sendable () -> String)
        добавить("PreferencePanes.NSPrefPaneHelpMenuInfoPListKey() get", "String", "{ PreferencePanes.NSPrefPaneHelpMenuInfoPListKey } as @Sendable () -> String", { PreferencePanes.NSPrefPaneHelpMenuInfoPListKey } as @Sendable () -> String)
        добавить("PreferencePanes.NSPrefPaneHelpMenuTitleKey() get", "String", "{ PreferencePanes.NSPrefPaneHelpMenuTitleKey } as @Sendable () -> String", { PreferencePanes.NSPrefPaneHelpMenuTitleKey } as @Sendable () -> String)
        добавить("PreferencePanes.NSPreferencePane.assignMainView(NSPreferencePane)", "Void", "{ $0.assignMainView() } as @MainActor @Sendable (NSPreferencePane) -> Void", { $0.assignMainView() } as @MainActor @Sendable (NSPreferencePane) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.autoSaveTextFields(NSPreferencePane)", "Bool", "{ $0.autoSaveTextFields } as @MainActor @Sendable (NSPreferencePane) -> Bool", { $0.autoSaveTextFields } as @MainActor @Sendable (NSPreferencePane) -> Bool, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.didSelect(NSPreferencePane)", "Void", "{ $0.didSelect() } as @MainActor @Sendable (NSPreferencePane) -> Void", { $0.didSelect() } as @MainActor @Sendable (NSPreferencePane) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.didUnselect(NSPreferencePane)", "Void", "{ $0.didUnselect() } as @MainActor @Sendable (NSPreferencePane) -> Void", { $0.didUnselect() } as @MainActor @Sendable (NSPreferencePane) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.isSelected(NSPreferencePane)", "Bool", "{ $0.isSelected } as @MainActor @Sendable (NSPreferencePane) -> Bool", { $0.isSelected } as @MainActor @Sendable (NSPreferencePane) -> Bool, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.mainNibName(NSPreferencePane)", "String", "{ $0.mainNibName } as @MainActor @Sendable (NSPreferencePane) -> String", { $0.mainNibName } as @MainActor @Sendable (NSPreferencePane) -> String, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.mainViewDidLoad(NSPreferencePane)", "Void", "{ $0.mainViewDidLoad() } as @MainActor @Sendable (NSPreferencePane) -> Void", { $0.mainViewDidLoad() } as @MainActor @Sendable (NSPreferencePane) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.reply(NSPreferencePane,Bool)", "Void", "{ $0.reply(toShouldUnselect: $1) } as @MainActor @Sendable (NSPreferencePane, Bool) -> Void", { $0.reply(toShouldUnselect: $1) } as @MainActor @Sendable (NSPreferencePane, Bool) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.shouldUnselect(NSPreferencePane)", "NSPreferencePaneUnselectReply", "{ $0.shouldUnselect } as @MainActor @Sendable (NSPreferencePane) -> NSPreferencePaneUnselectReply", { $0.shouldUnselect } as @MainActor @Sendable (NSPreferencePane) -> NSPreferencePaneUnselectReply, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.updateHelpMenu(NSPreferencePane,[[String : String]]?)", "Void", "{ $0.updateHelpMenu(with: $1) } as @MainActor @Sendable (NSPreferencePane, [[String : String]]?) -> Void", { $0.updateHelpMenu(with: $1) } as @MainActor @Sendable (NSPreferencePane, [[String : String]]?) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.willSelect(NSPreferencePane)", "Void", "{ $0.willSelect() } as @MainActor @Sendable (NSPreferencePane) -> Void", { $0.willSelect() } as @MainActor @Sendable (NSPreferencePane) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePane.willUnselect(NSPreferencePane)", "Void", "{ $0.willUnselect() } as @MainActor @Sendable (NSPreferencePane) -> Void", { $0.willUnselect() } as @MainActor @Sendable (NSPreferencePane) -> Void, главныйАктор: true)
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.!=(NSPreferencePaneUnselectReply,NSPreferencePaneUnselectReply)", "Bool", "{ $0 != $1 } as @Sendable (NSPreferencePaneUnselectReply, NSPreferencePaneUnselectReply) -> Bool", { $0 != $1 } as @Sendable (NSPreferencePaneUnselectReply, NSPreferencePaneUnselectReply) -> Bool)
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.hashValue(NSPreferencePaneUnselectReply)", "Int", "{ $0.hashValue } as @Sendable (NSPreferencePaneUnselectReply) -> Int", { $0.hashValue } as @Sendable (NSPreferencePaneUnselectReply) -> Int)
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.init(rawValue:UInt)", "NSPreferencePaneUnselectReply?", "{ NSPreferencePaneUnselectReply(rawValue: $0) } as @Sendable (UInt) -> NSPreferencePaneUnselectReply?", { NSPreferencePaneUnselectReply(rawValue: $0) } as @Sendable (UInt) -> NSPreferencePaneUnselectReply?)
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.unselectCancel()", "NSPreferencePaneUnselectReply", "{ NSPreferencePaneUnselectReply.unselectCancel } as @Sendable () -> NSPreferencePaneUnselectReply", { NSPreferencePaneUnselectReply.unselectCancel } as @Sendable () -> NSPreferencePaneUnselectReply)
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.unselectLater()", "NSPreferencePaneUnselectReply", "{ NSPreferencePaneUnselectReply.unselectLater } as @Sendable () -> NSPreferencePaneUnselectReply", { NSPreferencePaneUnselectReply.unselectLater } as @Sendable () -> NSPreferencePaneUnselectReply)
        добавить("PreferencePanes.NSPreferencePaneUnselectReply.unselectNow()", "NSPreferencePaneUnselectReply", "{ NSPreferencePaneUnselectReply.unselectNow } as @Sendable () -> NSPreferencePaneUnselectReply", { NSPreferencePaneUnselectReply.unselectNow } as @Sendable () -> NSPreferencePaneUnselectReply)
    }
}
#endif
