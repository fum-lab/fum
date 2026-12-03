// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import DVDPlayback
import Darwin
import Foundation

@MainActor func примерDVDPlayback(_ числа: inout [String: String]) {
    let _: Int32.Type = Darwin.OSStatus.self
    числа["DVDPlayback.DVDAspectRatio.init(rawValue:Int16)"] = String(DVDAspectRatio.ratio16x9.rawValue as Int16)
    числа["DVDPlayback.DVDAudioFormat.init(rawValue:Int16)"] = String(DVDAudioFormat.ac3Format.rawValue as Int16)
    числа["DVDPlayback.DVDDomainCode.init(rawValue:UInt32)"] = String(DVDDomainCode.dvdamgmDomain.rawValue as UInt32)
    числа["DVDPlayback.DVDEventCode.init(rawValue:UInt32)"] = String(DVDEventCode.GPRM.rawValue as UInt32)
    числа["DVDPlayback.DVDFormat.init(rawValue:Int16)"] = String(DVDFormat.NTSC.rawValue as Int16)
    числа["DVDPlayback.DVDMenu.init(rawValue:UInt32)"] = String(DVDMenu.PTT.rawValue as UInt32)
    числа["DVDPlayback.DVDScanDirection.init(rawValue:Int8)"] = String(DVDScanDirection.backward.rawValue as Int8)
    числа["DVDPlayback.DVDScanRate.init(rawValue:Int16)"] = String(DVDScanRate.rate16x.rawValue as Int16)
    числа["DVDPlayback.DVDState.init(rawValue:Darwin.OSStatus)"] = String(DVDState.idle.rawValue as Int32)
    числа["DVDPlayback.DVDUserNavigation.init(rawValue:UInt32)"] = String(DVDUserNavigation.enter.rawValue as UInt32)
}
