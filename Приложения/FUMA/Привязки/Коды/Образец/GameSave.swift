// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import GameSave

@MainActor func примерGameSave(_ числа: inout [String: String]) {
    числа["GameSave.GSSyncState.init(rawValue:Int)"] = String(GSSyncState.closed.rawValue as Int)
}
