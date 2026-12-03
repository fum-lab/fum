// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Quartz

@MainActor func примерQuartz(_ значения: inout [String: String]) {
    значения["Quartz.IKCameraDeviceViewDisplayMode.init(rawValue:Int)"] = String(IKCameraDeviceViewDisplayMode.icon.rawValue as Int)
    значения["Quartz.IKCameraDeviceViewTransferMode.init(rawValue:Int)"] = String(IKCameraDeviceViewTransferMode.fileBased.rawValue as Int)
    значения["Quartz.IKDeviceBrowserViewDisplayMode.init(rawValue:Int)"] = String(IKDeviceBrowserViewDisplayMode.icon.rawValue as Int)
    значения["Quartz.IKImageBrowserCellState.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IKImageBrowserCellState(rawValue: n).rawValue }
    значения["Quartz.IKImageBrowserDropOperation.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in IKImageBrowserDropOperation(rawValue: n).rawValue }
    значения["Quartz.IKScannerDeviceViewDisplayMode.init(rawValue:Int)"] = String(IKScannerDeviceViewDisplayMode.advanced.rawValue as Int)
    значения["Quartz.IKScannerDeviceViewTransferMode.init(rawValue:Int)"] = String(IKScannerDeviceViewTransferMode.fileBased.rawValue as Int)
}
