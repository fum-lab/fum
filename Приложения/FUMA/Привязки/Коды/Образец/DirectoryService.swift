// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import DirectoryService
import Foundation

@MainActor func примерDirectoryService(_ значения: inout [String: String]) {
    значения["DirectoryService.tDirPatternMatch.init(rawValue:UInt32)"] = подобрать { (n: UInt32) -> UInt32? in tDirPatternMatch(rawValue: n).rawValue }
    значения["DirectoryService.tDirStatus.init(rawValue:Int32)"] = подобрать { (n: Int32) -> Int32? in tDirStatus(rawValue: n).rawValue }
}
