// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation
import GameController

@MainActor func примерGameController(_ числа: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    числа["GameController.GCControllerElement.SystemGestureState.init(rawValue:Int)"] = String(GCControllerElement.SystemGestureState.disabled.rawValue as Int)
    числа["GameController.GCControllerHomeButtonSettingCustomizationStatus.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingCustomizationStatus.systemDefault.rawValue as Int)
    числа["GameController.GCControllerHomeButtonSettingInAppAction.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingInAppAction.disabled.rawValue as Int)
    числа["GameController.GCControllerHomeButtonSettingSystemAction.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingSystemAction.disabled.rawValue as Int)
    числа["GameController.GCControllerHomeButtonSettingsCustomizationActivity.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingsCustomizationActivity.customizeInAppAction.rawValue as Int)
    числа["GameController.GCControllerPlayerIndex.init(rawValue:Int)"] = String(GCControllerPlayerIndex.index1.rawValue as Int)
    числа["GameController.GCControllerTouchpad.TouchState.init(rawValue:Int)"] = String(GCControllerTouchpad.TouchState.down.rawValue as Int)
    числа["GameController.GCDeviceBattery.State.init(rawValue:Int)"] = String(GCDeviceBattery.State.charging.rawValue as Int)
    числа["GameController.GCDevicePhysicalInputElementChange.init(rawValue:Int)"] = String(GCDevicePhysicalInputElementChange.changed.rawValue as Int)
    числа["GameController.GCDualSenseAdaptiveTrigger.Mode.init(rawValue:Int)"] = String(GCDualSenseAdaptiveTrigger.Mode.feedback.rawValue as Int)
    числа["GameController.GCDualSenseAdaptiveTrigger.Status.init(rawValue:Int)"] = String(GCDualSenseAdaptiveTrigger.Status.feedbackLoadApplied.rawValue as Int)
    числа["GameController.GCKeyCode.init(rawValue:CoreFoundation.CFIndex)"] = String(GCKeyCode.F1.rawValue as Int)
    числа["GameController.GCPhysicalInputSourceDirection.init(rawValue:UInt)"] = String(GCPhysicalInputSourceDirection.down.rawValue as UInt)
}
