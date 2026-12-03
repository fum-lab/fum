// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import CoreFoundation
import Foundation
import GameController

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыGameController() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("GameController.GCControllerElement.SystemGestureState.rawValue(GCControllerElement.SystemGestureState)", "Int", "{ $0.rawValue } as @Sendable (GCControllerElement.SystemGestureState) -> Int", { $0.rawValue } as @Sendable (GCControllerElement.SystemGestureState) -> Int)
        добавить("GameController.GCControllerHomeButtonSettingCustomizationStatus.rawValue(GCControllerHomeButtonSettingCustomizationStatus)", "Int", "{ $0.rawValue } as @Sendable (GCControllerHomeButtonSettingCustomizationStatus) -> Int", { $0.rawValue } as @Sendable (GCControllerHomeButtonSettingCustomizationStatus) -> Int)
        добавить("GameController.GCControllerHomeButtonSettingInAppAction.rawValue(GCControllerHomeButtonSettingInAppAction)", "Int", "{ $0.rawValue } as @Sendable (GCControllerHomeButtonSettingInAppAction) -> Int", { $0.rawValue } as @Sendable (GCControllerHomeButtonSettingInAppAction) -> Int)
        добавить("GameController.GCControllerHomeButtonSettingSystemAction.rawValue(GCControllerHomeButtonSettingSystemAction)", "Int", "{ $0.rawValue } as @Sendable (GCControllerHomeButtonSettingSystemAction) -> Int", { $0.rawValue } as @Sendable (GCControllerHomeButtonSettingSystemAction) -> Int)
        добавить("GameController.GCControllerHomeButtonSettingsCustomizationActivity.rawValue(GCControllerHomeButtonSettingsCustomizationActivity)", "Int", "{ $0.rawValue } as @Sendable (GCControllerHomeButtonSettingsCustomizationActivity) -> Int", { $0.rawValue } as @Sendable (GCControllerHomeButtonSettingsCustomizationActivity) -> Int)
        добавить("GameController.GCControllerPlayerIndex.rawValue(GCControllerPlayerIndex)", "Int", "{ $0.rawValue } as @Sendable (GCControllerPlayerIndex) -> Int", { $0.rawValue } as @Sendable (GCControllerPlayerIndex) -> Int)
        добавить("GameController.GCControllerTouchpad.TouchState.rawValue(GCControllerTouchpad.TouchState)", "Int", "{ $0.rawValue } as @Sendable (GCControllerTouchpad.TouchState) -> Int", { $0.rawValue } as @Sendable (GCControllerTouchpad.TouchState) -> Int)
        добавить("GameController.GCDeviceBattery.State.rawValue(GCDeviceBattery.State)", "Int", "{ $0.rawValue } as @Sendable (GCDeviceBattery.State) -> Int", { $0.rawValue } as @Sendable (GCDeviceBattery.State) -> Int)
        добавить("GameController.GCDevicePhysicalInputElementChange.rawValue(GCDevicePhysicalInputElementChange)", "Int", "{ $0.rawValue } as @Sendable (GCDevicePhysicalInputElementChange) -> Int", { $0.rawValue } as @Sendable (GCDevicePhysicalInputElementChange) -> Int)
        добавить("GameController.GCDualSenseAdaptiveTrigger.Mode.rawValue(GCDualSenseAdaptiveTrigger.Mode)", "Int", "{ $0.rawValue } as @Sendable (GCDualSenseAdaptiveTrigger.Mode) -> Int", { $0.rawValue } as @Sendable (GCDualSenseAdaptiveTrigger.Mode) -> Int)
        добавить("GameController.GCDualSenseAdaptiveTrigger.Status.rawValue(GCDualSenseAdaptiveTrigger.Status)", "Int", "{ $0.rawValue } as @Sendable (GCDualSenseAdaptiveTrigger.Status) -> Int", { $0.rawValue } as @Sendable (GCDualSenseAdaptiveTrigger.Status) -> Int)
        добавить("GameController.GCHapticsLocality.rawValue(GCHapticsLocality)", "String", "{ $0.rawValue } as @Sendable (GCHapticsLocality) -> String", { $0.rawValue } as @Sendable (GCHapticsLocality) -> String)
        добавить("GameController.GCKeyCode.rawValue(GCKeyCode)", "Int", "{ $0.rawValue } as @Sendable (GCKeyCode) -> Int", { $0.rawValue } as @Sendable (GCKeyCode) -> Int)
        добавить("GameController.GCPhysicalInputSourceDirection.rawValue(GCPhysicalInputSourceDirection)", "UInt", "{ $0.rawValue } as @Sendable (GCPhysicalInputSourceDirection) -> UInt", { $0.rawValue } as @Sendable (GCPhysicalInputSourceDirection) -> UInt)
    }
}
#endif
