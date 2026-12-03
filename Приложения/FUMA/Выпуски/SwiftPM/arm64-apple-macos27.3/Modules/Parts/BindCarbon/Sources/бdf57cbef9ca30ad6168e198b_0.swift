// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Carbon
import Darwin
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdf57cbef9ca30ad6168e198b_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Carbon.AESetInteractionAllowed(AEInteractAllowed)", "Darwin.OSErr", "Carbon.AESetInteractionAllowed as @Sendable (AEInteractAllowed) -> Darwin.OSErr", Carbon.AESetInteractionAllowed as @Sendable (AEInteractAllowed) -> Darwin.OSErr, зависимости: ["Darwin"])
        добавить("Carbon.DisableSecureEventInput()", "Darwin.OSStatus", "Carbon.DisableSecureEventInput as @Sendable () -> Darwin.OSStatus", Carbon.DisableSecureEventInput as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("Carbon.EnableSecureEventInput()", "Darwin.OSStatus", "Carbon.EnableSecureEventInput as @Sendable () -> Darwin.OSStatus", Carbon.EnableSecureEventInput as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("Carbon.FPShowHideFontPanel()", "Darwin.OSStatus", "Carbon.FPShowHideFontPanel as @Sendable () -> Darwin.OSStatus", Carbon.FPShowHideFontPanel as @Sendable () -> Darwin.OSStatus, зависимости: ["Darwin"])
        добавить("Carbon.HIObjectAddDelegate(HIObject,HIObject,HIDelegatePosition)", "Darwin.OSStatus", "Carbon.HIObjectAddDelegate as @MainActor @Sendable (HIObject, HIObject, HIDelegatePosition) -> Darwin.OSStatus", Carbon.HIObjectAddDelegate as @MainActor @Sendable (HIObject, HIObject, HIDelegatePosition) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.HIObjectRemoveDelegate(HIObject,HIObject,HIDelegatePosition)", "Darwin.OSStatus", "Carbon.HIObjectRemoveDelegate as @MainActor @Sendable (HIObject, HIObject, HIDelegatePosition) -> Darwin.OSStatus", Carbon.HIObjectRemoveDelegate as @MainActor @Sendable (HIObject, HIObject, HIDelegatePosition) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.HIObjectUnregisterClass(HIObjectClass)", "Darwin.OSStatus", "Carbon.HIObjectUnregisterClass as @MainActor @Sendable (HIObjectClass) -> Darwin.OSStatus", Carbon.HIObjectUnregisterClass as @MainActor @Sendable (HIObjectClass) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.MenuItemDataRec.cmdKey(MenuItemDataRec)", "Darwin.UniChar", "{ $0.cmdKey } as @MainActor @Sendable (MenuItemDataRec) -> Darwin.UniChar", { $0.cmdKey } as @MainActor @Sendable (MenuItemDataRec) -> Darwin.UniChar, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.MenuItemDataRec.mark(MenuItemDataRec)", "Darwin.UniChar", "{ $0.mark } as @MainActor @Sendable (MenuItemDataRec) -> Darwin.UniChar", { $0.mark } as @MainActor @Sendable (MenuItemDataRec) -> Darwin.UniChar, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.RemoveEventLoopTimer(EventLoopTimer)", "Darwin.OSStatus", "Carbon.RemoveEventLoopTimer as @MainActor @Sendable (EventLoopTimer) -> Darwin.OSStatus", Carbon.RemoveEventLoopTimer as @MainActor @Sendable (EventLoopTimer) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.SRCallBackStruct.status(SRCallBackStruct)", "Darwin.OSErr", "{ $0.status } as @MainActor @Sendable (SRCallBackStruct) -> Darwin.OSErr", { $0.status } as @MainActor @Sendable (SRCallBackStruct) -> Darwin.OSErr, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.TISDeselectInputSource(TISInputSource)", "Darwin.OSStatus", "Carbon.TISDeselectInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus", Carbon.TISDeselectInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.TISDisableInputSource(TISInputSource)", "Darwin.OSStatus", "Carbon.TISDisableInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus", Carbon.TISDisableInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.TISEnableInputSource(TISInputSource)", "Darwin.OSStatus", "Carbon.TISEnableInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus", Carbon.TISEnableInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.TISSelectInputSource(TISInputSource)", "Darwin.OSStatus", "Carbon.TISSelectInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus", Carbon.TISSelectInputSource as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
        добавить("Carbon.TISSetInputMethodKeyboardLayoutOverride(TISInputSource)", "Darwin.OSStatus", "Carbon.TISSetInputMethodKeyboardLayoutOverride as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus", Carbon.TISSetInputMethodKeyboardLayoutOverride as @MainActor @Sendable (TISInputSource) -> Darwin.OSStatus, зависимости: ["Darwin"], главныйАктор: true)
    }
}
#endif
