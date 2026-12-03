// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import Swift

@MainActor func примерSwift(_ значения: inout [String: String]) {
    let _: UInt8.Type = JobPriority.RawValue.self
    значения["Swift.CodingUserInfoKey.init(rawValue:String)"] = подобрать { (n: String) -> String? in CodingUserInfoKey(rawValue: n)?.rawValue }
    значения["Swift.FloatingPointSign.init(rawValue:Int)"] = String(FloatingPointSign.minus.rawValue as Int)
    значения["Swift.JobPriority.init(rawValue:JobPriority.RawValue)"] = подобрать { (n: UInt8) -> UInt8? in JobPriority(rawValue: n).rawValue }
    значения["Swift.TaskPriority.init(rawValue:UInt8)"] = String(TaskPriority.background.rawValue as UInt8)
    значения["Swift.Unicode.CanonicalCombiningClass.init(rawValue:UInt8)"] = String(Unicode.CanonicalCombiningClass.above.rawValue as UInt8)
    значения["Swift.Unicode.UTF8.ValidationError.Kind.init(rawValue:UInt8)"] = String(Unicode.UTF8.ValidationError.Kind.invalidNonSurrogateCodePointByte.rawValue as UInt8)
}
