// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import SharedWithYouCore

@MainActor func примерSharedWithYouCore(_ значения: inout [String: String]) {
    значения["SharedWithYouCore.SWCollaborationIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in SWCollaborationIdentifier(rawValue: n).rawValue }
    значения["SharedWithYouCore.SWLocalCollaborationIdentifier.init(rawValue:String)"] = подобрать { (n: String) -> String? in SWLocalCollaborationIdentifier(rawValue: n).rawValue }
}
