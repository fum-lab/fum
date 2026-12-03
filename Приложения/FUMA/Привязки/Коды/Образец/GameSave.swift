// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import GameSave

@MainActor func примерGameSave(_ значения: inout [String: String]) {
    значения["GameSave.GSSyncState.init(rawValue:Int)"] = String(GSSyncState.closed.rawValue as Int)
}
