// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Quartz

@MainActor func примерQuartz(_ числа: inout [String: String]) {
    числа["Quartz.IKCameraDeviceViewDisplayMode.init(rawValue:Int)"] = String(IKCameraDeviceViewDisplayMode.icon.rawValue as Int)
    числа["Quartz.IKCameraDeviceViewTransferMode.init(rawValue:Int)"] = String(IKCameraDeviceViewTransferMode.fileBased.rawValue as Int)
    числа["Quartz.IKDeviceBrowserViewDisplayMode.init(rawValue:Int)"] = String(IKDeviceBrowserViewDisplayMode.icon.rawValue as Int)
    числа["Quartz.IKImageBrowserCellState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IKImageBrowserCellState(rawValue: n).rawValue }
    числа["Quartz.IKImageBrowserDropOperation.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IKImageBrowserDropOperation(rawValue: n).rawValue }
    числа["Quartz.IKScannerDeviceViewDisplayMode.init(rawValue:Int)"] = String(IKScannerDeviceViewDisplayMode.advanced.rawValue as Int)
    числа["Quartz.IKScannerDeviceViewTransferMode.init(rawValue:Int)"] = String(IKScannerDeviceViewTransferMode.fileBased.rawValue as Int)
}
