// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreFoundation
import Foundation
import GameController

@MainActor func примерGameController(_ значения: inout [String: String]) {
    let _: Int.Type = CoreFoundation.CFIndex.self
    значения["GameController.GCAxisElementName.init(rawValue:String)"] = String(GCAxisElementName.steeringWheel.rawValue as String)
    значения["GameController.GCButtonElementName.init(rawValue:String)"] = String(GCButtonElementName.a.rawValue as String)
    значения["GameController.GCControllerElement.SystemGestureState.init(rawValue:Int)"] = String(GCControllerElement.SystemGestureState.disabled.rawValue as Int)
    значения["GameController.GCControllerHomeButtonSettingCustomizationStatus.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingCustomizationStatus.systemDefault.rawValue as Int)
    значения["GameController.GCControllerHomeButtonSettingInAppAction.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingInAppAction.disabled.rawValue as Int)
    значения["GameController.GCControllerHomeButtonSettingSystemAction.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingSystemAction.disabled.rawValue as Int)
    значения["GameController.GCControllerHomeButtonSettingsCustomizationActivity.init(rawValue:Int)"] = String(GCControllerHomeButtonSettingsCustomizationActivity.customizeInAppAction.rawValue as Int)
    значения["GameController.GCControllerPlayerIndex.init(rawValue:Int)"] = String(GCControllerPlayerIndex.index1.rawValue as Int)
    значения["GameController.GCControllerTouchpad.TouchState.init(rawValue:Int)"] = String(GCControllerTouchpad.TouchState.down.rawValue as Int)
    значения["GameController.GCDeviceBattery.State.init(rawValue:Int)"] = String(GCDeviceBattery.State.charging.rawValue as Int)
    значения["GameController.GCDevicePhysicalInputElementChange.init(rawValue:Int)"] = String(GCDevicePhysicalInputElementChange.changed.rawValue as Int)
    значения["GameController.GCDirectionPadElementName.init(rawValue:String)"] = String(GCDirectionPadElementName.directionPad.rawValue as String)
    значения["GameController.GCDualSenseAdaptiveTrigger.Mode.init(rawValue:Int)"] = String(GCDualSenseAdaptiveTrigger.Mode.feedback.rawValue as Int)
    значения["GameController.GCDualSenseAdaptiveTrigger.Status.init(rawValue:Int)"] = String(GCDualSenseAdaptiveTrigger.Status.feedbackLoadApplied.rawValue as Int)
    значения["GameController.GCHapticsLocality.init(rawValue:String)"] = String(GCHapticsLocality.all.rawValue as String)
    значения["GameController.GCKeyCode.init(rawValue:CoreFoundation.CFIndex)"] = String(GCKeyCode.F1.rawValue as Int)
    значения["GameController.GCPhysicalInputElementName.init(rawValue:String)"] = String(GCPhysicalInputElementName.shifter.rawValue as String)
    значения["GameController.GCPhysicalInputSourceDirection.init(rawValue:UInt)"] = String(GCPhysicalInputSourceDirection.down.rawValue as UInt)
    значения["GameController.GCSwitchElementName.init(rawValue:String)"] = подобрать { (n: String) -> String? in GCSwitchElementName(rawValue: n).rawValue }
}
