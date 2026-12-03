// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import DirectoryService
import Foundation

@MainActor func примерDirectoryService(_ числа: inout [String: String]) {
    числа["DirectoryService.tDirPatternMatch.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in tDirPatternMatch(rawValue: n).rawValue }
    числа["DirectoryService.tDirStatus.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in tDirStatus(rawValue: n).rawValue }
}
