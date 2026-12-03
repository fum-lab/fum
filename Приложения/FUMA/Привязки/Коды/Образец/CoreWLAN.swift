// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import CoreWLAN
import Foundation

@MainActor func примерCoreWLAN(_ значения: inout [String: String]) {
    значения["CoreWLAN.CWChannelBand.init(rawValue:Int)"] = String(CWChannelBand.band2GHz.rawValue as Int)
    значения["CoreWLAN.CWChannelWidth.init(rawValue:Int)"] = String(CWChannelWidth.width160MHz.rawValue as Int)
    значения["CoreWLAN.CWCipherKeyFlags.init(rawValue:UInt)"] = String(CWCipherKeyFlags.multicast.rawValue as UInt)
    значения["CoreWLAN.CWErr.init(rawValue:Int)"] = String(CWErr.cwAssociationDeniedErr.rawValue as Int)
    значения["CoreWLAN.CWEventType.init(rawValue:Int)"] = String(CWEventType.bssidDidChange.rawValue as Int)
    значения["CoreWLAN.CWInterfaceMode.init(rawValue:Int)"] = String(CWInterfaceMode.IBSS.rawValue as Int)
    значения["CoreWLAN.CWKeychainDomain.init(rawValue:Int)"] = String(CWKeychainDomain.none.rawValue as Int)
    значения["CoreWLAN.CWPHYMode.init(rawValue:Int)"] = String(CWPHYMode.mode11a.rawValue as Int)
    значения["CoreWLAN.CWSecurity.init(rawValue:Int)"] = String(CWSecurity.OWE.rawValue as Int)
}
