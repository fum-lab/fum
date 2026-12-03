// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MediaIntelligence

@MainActor func примерMediaIntelligence(_ значения: inout [String: String]) {
    значения["MediaIntelligence.FaceGroupAnalyzer.Entity.ID.init(rawValue:String)"] = подобрать { (n: String) -> String? in FaceGroupAnalyzer.Entity.ID(rawValue: n).rawValue }
    значения["MediaIntelligence.FaceGroupAnalyzer.Face.ID.init(rawValue:String)"] = подобрать { (n: String) -> String? in FaceGroupAnalyzer.Face.ID(rawValue: n).rawValue }
    значения["MediaIntelligence.FaceGroupAnalyzer.State.init(rawValue:Int)"] = String(FaceGroupAnalyzer.State.ready.rawValue as Int)
    значения["MediaIntelligence.MediaIntelligenceImageAsset.ID.init(rawValue:String)"] = подобрать { (n: String) -> String? in MediaIntelligenceImageAsset.ID(rawValue: n).rawValue }
    значения["MediaIntelligence.MediaIntelligenceVideoAsset.ID.init(rawValue:String)"] = подобрать { (n: String) -> String? in MediaIntelligenceVideoAsset.ID(rawValue: n).rawValue }
}
