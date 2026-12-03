// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import AVFoundation
import CoreMedia
import Foundation
@MainActor func часть261(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "AVFoundation.AVAudioMixInputParametersTrackID.init(rawValue:CoreMedia.CMPersistentTrackID)", { AVAudioMixInputParametersTrackID(rawValue: $0) } as @Sendable (CoreMedia.CMPersistentTrackID) -> AVAudioMixInputParametersTrackID?)
    } else {
        try обработать("AVFoundation.AVAudioMixInputParametersTrackID.init(rawValue:CoreMedia.CMPersistentTrackID)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
