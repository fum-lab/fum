// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SensitiveContentAnalysis

extension КаталогAPI {
    mutating func бdab3285b0055380a71143777() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.shouldIndicateSensitivity(SCSensitivityAnalysis)", "Bool", "{ $0.shouldIndicateSensitivity } as @Sendable (SCSensitivityAnalysis) -> Bool", { $0.shouldIndicateSensitivity } as @Sendable (SCSensitivityAnalysis) -> Bool)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.shouldInterruptVideo(SCSensitivityAnalysis)", "Bool", "{ $0.shouldInterruptVideo } as @Sendable (SCSensitivityAnalysis) -> Bool", { $0.shouldInterruptVideo } as @Sendable (SCSensitivityAnalysis) -> Bool)
        добавить("SensitiveContentAnalysis.SCSensitivityAnalysis.shouldMuteAudio(SCSensitivityAnalysis)", "Bool", "{ $0.shouldMuteAudio } as @Sendable (SCSensitivityAnalysis) -> Bool", { $0.shouldMuteAudio } as @Sendable (SCSensitivityAnalysis) -> Bool)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.StreamDirection.!=(SCVideoStreamAnalyzer.StreamDirection,SCVideoStreamAnalyzer.StreamDirection)", "Bool", "{ $0 != $1 } as @Sendable (SCVideoStreamAnalyzer.StreamDirection, SCVideoStreamAnalyzer.StreamDirection) -> Bool", { $0 != $1 } as @Sendable (SCVideoStreamAnalyzer.StreamDirection, SCVideoStreamAnalyzer.StreamDirection) -> Bool)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.StreamDirection.hashValue(SCVideoStreamAnalyzer.StreamDirection)", "Int", "{ $0.hashValue } as @Sendable (SCVideoStreamAnalyzer.StreamDirection) -> Int", { $0.hashValue } as @Sendable (SCVideoStreamAnalyzer.StreamDirection) -> Int)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.StreamDirection.incoming()", "SCVideoStreamAnalyzer.StreamDirection", "{ SCVideoStreamAnalyzer.StreamDirection.incoming } as @Sendable () -> SCVideoStreamAnalyzer.StreamDirection", { SCVideoStreamAnalyzer.StreamDirection.incoming } as @Sendable () -> SCVideoStreamAnalyzer.StreamDirection)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.StreamDirection.init(rawValue:Int)", "SCVideoStreamAnalyzer.StreamDirection?", "{ SCVideoStreamAnalyzer.StreamDirection(rawValue: $0) } as @Sendable (Int) -> SCVideoStreamAnalyzer.StreamDirection?", { SCVideoStreamAnalyzer.StreamDirection(rawValue: $0) } as @Sendable (Int) -> SCVideoStreamAnalyzer.StreamDirection?)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.StreamDirection.outgoing()", "SCVideoStreamAnalyzer.StreamDirection", "{ SCVideoStreamAnalyzer.StreamDirection.outgoing } as @Sendable () -> SCVideoStreamAnalyzer.StreamDirection", { SCVideoStreamAnalyzer.StreamDirection.outgoing } as @Sendable () -> SCVideoStreamAnalyzer.StreamDirection)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.analysis(SCVideoStreamAnalyzer)", "SCSensitivityAnalysis?", "{ $0.analysis } as @MainActor @Sendable (SCVideoStreamAnalyzer) -> SCSensitivityAnalysis?", { $0.analysis } as @MainActor @Sendable (SCVideoStreamAnalyzer) -> SCSensitivityAnalysis?, главныйАктор: true)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.continueStream(SCVideoStreamAnalyzer)", "Void", "{ $0.continueStream() } as @MainActor @Sendable (SCVideoStreamAnalyzer) -> Void", { $0.continueStream() } as @MainActor @Sendable (SCVideoStreamAnalyzer) -> Void, главныйАктор: true)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.endAnalysis(SCVideoStreamAnalyzer)", "Void", "{ $0.endAnalysis() } as @MainActor @Sendable (SCVideoStreamAnalyzer) -> Void", { $0.endAnalysis() } as @MainActor @Sendable (SCVideoStreamAnalyzer) -> Void, главныйАктор: true)
        добавить("SensitiveContentAnalysis.SCVideoStreamAnalyzer.init(participantUUID:String,streamDirection:SCVideoStreamAnalyzer.StreamDirection) throws", "SCVideoStreamAnalyzer", "{ try SCVideoStreamAnalyzer(participantUUID: $0, streamDirection: $1) } as @MainActor @Sendable (String, SCVideoStreamAnalyzer.StreamDirection) throws -> SCVideoStreamAnalyzer", { try SCVideoStreamAnalyzer(participantUUID: $0, streamDirection: $1) } as @MainActor @Sendable (String, SCVideoStreamAnalyzer.StreamDirection) throws -> SCVideoStreamAnalyzer, главныйАктор: true)
    }
}
