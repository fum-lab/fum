// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import DVDPlayback
import Darwin
import Foundation

@MainActor func примерDVDPlayback(_ значения: inout [String: String]) {
    let _: Int32.Type = Darwin.OSStatus.self
    значения["DVDPlayback.DVDAspectRatio.init(rawValue:Int16)"] = String(DVDAspectRatio.ratio16x9.rawValue as Int16)
    значения["DVDPlayback.DVDAudioFormat.init(rawValue:Int16)"] = String(DVDAudioFormat.ac3Format.rawValue as Int16)
    значения["DVDPlayback.DVDDomainCode.init(rawValue:UInt32)"] = String(DVDDomainCode.dvdamgmDomain.rawValue as UInt32)
    значения["DVDPlayback.DVDEventCode.init(rawValue:UInt32)"] = String(DVDEventCode.GPRM.rawValue as UInt32)
    значения["DVDPlayback.DVDFormat.init(rawValue:Int16)"] = String(DVDFormat.NTSC.rawValue as Int16)
    значения["DVDPlayback.DVDMenu.init(rawValue:UInt32)"] = String(DVDMenu.PTT.rawValue as UInt32)
    значения["DVDPlayback.DVDScanDirection.init(rawValue:Int8)"] = String(DVDScanDirection.backward.rawValue as Int8)
    значения["DVDPlayback.DVDScanRate.init(rawValue:Int16)"] = String(DVDScanRate.rate16x.rawValue as Int16)
    значения["DVDPlayback.DVDState.init(rawValue:Darwin.OSStatus)"] = String(DVDState.idle.rawValue as Int32)
    значения["DVDPlayback.DVDUserNavigation.init(rawValue:UInt32)"] = String(DVDUserNavigation.enter.rawValue as UInt32)
}
