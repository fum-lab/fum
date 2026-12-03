// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import System

@MainActor func примерSystem(_ значения: inout [String: String]) {
    let _: UInt32.Type = CInterop.FileFlags.self
    значения["System.FileFlags.init(rawValue:CInterop.FileFlags)"] = String(FileFlags.archived.rawValue as UInt32)
}
