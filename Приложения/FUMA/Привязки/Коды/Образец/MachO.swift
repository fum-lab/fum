// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MachO

@MainActor func примерMachO(_ числа: inout [String: String]) {
    числа["MachO.DYLD_BOOL.init(rawValue:UInt32)"] = String(DYLD_BOOL.FALSE.rawValue as UInt32)
    числа["MachO.NSLinkEditErrors.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in NSLinkEditErrors(rawValue: n).rawValue }
    числа["MachO.NSObjectFileImageReturnCode.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in NSObjectFileImageReturnCode(rawValue: n).rawValue }
    числа["MachO.NSOtherErrorNumbers.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in NSOtherErrorNumbers(rawValue: n).rawValue }
    числа["MachO.dyld_image_mode.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in dyld_image_mode(rawValue: n).rawValue }
    числа["MachO.reloc_type_arm.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reloc_type_arm(rawValue: n).rawValue }
    числа["MachO.reloc_type_arm64.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reloc_type_arm64(rawValue: n).rawValue }
    числа["MachO.reloc_type_generic.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reloc_type_generic(rawValue: n).rawValue }
    числа["MachO.reloc_type_x86_64.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in reloc_type_x86_64(rawValue: n).rawValue }
}
