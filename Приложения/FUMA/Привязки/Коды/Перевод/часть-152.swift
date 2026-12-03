// @generated FUMA --перевести-вызовы-в-swift | Правьте поток вызовов или КаталогAPI.swift.
import Foundation
import Photos
@MainActor func часть16485(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAccessLevel.addOnly()", { PHAccessLevel.addOnly } as @Sendable () -> PHAccessLevel)
    } else {
        try обработать("Photos.PHAccessLevel.addOnly()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAccessLevel.rawValue(PHAccessLevel)", { $0.rawValue } as @Sendable (PHAccessLevel) -> Int)
    } else {
        try обработать("Photos.PHAccessLevel.rawValue(PHAccessLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16488(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAccessLevel.init(rawValue:Int)", { PHAccessLevel(rawValue: $0) } as @Sendable (Int) -> PHAccessLevel?)
    } else {
        try обработать("Photos.PHAccessLevel.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAccessLevel.rawValue(PHAccessLevel)", { $0.rawValue } as @Sendable (PHAccessLevel) -> Int)
    } else {
        try обработать("Photos.PHAccessLevel.rawValue(PHAccessLevel)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16491(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.AdjustmentsState.cameraAutoAdjusted()", { PHAsset.AdjustmentsState.cameraAutoAdjusted } as @Sendable () -> PHAsset.AdjustmentsState)
    } else {
        try обработать("Photos.PHAsset.AdjustmentsState.cameraAutoAdjusted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.AdjustmentsState.rawValue(PHAsset.AdjustmentsState)", { $0.rawValue } as @Sendable (PHAsset.AdjustmentsState) -> Int)
    } else {
        try обработать("Photos.PHAsset.AdjustmentsState.rawValue(PHAsset.AdjustmentsState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16494(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.AdjustmentsState.init(rawValue:Int)", { PHAsset.AdjustmentsState(rawValue: $0) } as @Sendable (Int) -> PHAsset.AdjustmentsState?)
    } else {
        try обработать("Photos.PHAsset.AdjustmentsState.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.AdjustmentsState.rawValue(PHAsset.AdjustmentsState)", { $0.rawValue } as @Sendable (PHAsset.AdjustmentsState) -> Int)
    } else {
        try обработать("Photos.PHAsset.AdjustmentsState.rawValue(PHAsset.AdjustmentsState)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16497(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.OriginalResourceChoice.compressed()", { PHAsset.OriginalResourceChoice.compressed } as @Sendable () -> PHAsset.OriginalResourceChoice)
    } else {
        try обработать("Photos.PHAsset.OriginalResourceChoice.compressed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.OriginalResourceChoice.rawValue(PHAsset.OriginalResourceChoice)", { $0.rawValue } as @Sendable (PHAsset.OriginalResourceChoice) -> Int)
    } else {
        try обработать("Photos.PHAsset.OriginalResourceChoice.rawValue(PHAsset.OriginalResourceChoice)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16500(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.OriginalResourceChoice.init(rawValue:Int)", { PHAsset.OriginalResourceChoice(rawValue: $0) } as @Sendable (Int) -> PHAsset.OriginalResourceChoice?)
    } else {
        try обработать("Photos.PHAsset.OriginalResourceChoice.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.OriginalResourceChoice.rawValue(PHAsset.OriginalResourceChoice)", { $0.rawValue } as @Sendable (PHAsset.OriginalResourceChoice) -> Int)
    } else {
        try обработать("Photos.PHAsset.OriginalResourceChoice.rawValue(PHAsset.OriginalResourceChoice)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16503(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackStyle.image()", { PHAsset.PlaybackStyle.image } as @Sendable () -> PHAsset.PlaybackStyle)
    } else {
        try обработать("Photos.PHAsset.PlaybackStyle.image()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackStyle.rawValue(PHAsset.PlaybackStyle)", { $0.rawValue } as @Sendable (PHAsset.PlaybackStyle) -> Int)
    } else {
        try обработать("Photos.PHAsset.PlaybackStyle.rawValue(PHAsset.PlaybackStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16506(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackStyle.init(rawValue:Int)", { PHAsset.PlaybackStyle(rawValue: $0) } as @Sendable (Int) -> PHAsset.PlaybackStyle?)
    } else {
        try обработать("Photos.PHAsset.PlaybackStyle.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackStyle.rawValue(PHAsset.PlaybackStyle)", { $0.rawValue } as @Sendable (PHAsset.PlaybackStyle) -> Int)
    } else {
        try обработать("Photos.PHAsset.PlaybackStyle.rawValue(PHAsset.PlaybackStyle)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16509(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackVariation.autoloop()", { PHAsset.PlaybackVariation.autoloop } as @Sendable () -> PHAsset.PlaybackVariation)
    } else {
        try обработать("Photos.PHAsset.PlaybackVariation.autoloop()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackVariation.rawValue(PHAsset.PlaybackVariation)", { $0.rawValue } as @Sendable (PHAsset.PlaybackVariation) -> Int)
    } else {
        try обработать("Photos.PHAsset.PlaybackVariation.rawValue(PHAsset.PlaybackVariation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16512(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackVariation.init(rawValue:Int)", { PHAsset.PlaybackVariation(rawValue: $0) } as @Sendable (Int) -> PHAsset.PlaybackVariation?)
    } else {
        try обработать("Photos.PHAsset.PlaybackVariation.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.PlaybackVariation.rawValue(PHAsset.PlaybackVariation)", { $0.rawValue } as @Sendable (PHAsset.PlaybackVariation) -> Int)
    } else {
        try обработать("Photos.PHAsset.PlaybackVariation.rawValue(PHAsset.PlaybackVariation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16515(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.Rating.five()", { PHAsset.Rating.five } as @Sendable () -> PHAsset.Rating)
    } else {
        try обработать("Photos.PHAsset.Rating.five()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.Rating.rawValue(PHAsset.Rating)", { $0.rawValue } as @Sendable (PHAsset.Rating) -> Int)
    } else {
        try обработать("Photos.PHAsset.Rating.rawValue(PHAsset.Rating)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16518(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.Rating.init(rawValue:Int)", { PHAsset.Rating(rawValue: $0) } as @Sendable (Int) -> PHAsset.Rating?)
    } else {
        try обработать("Photos.PHAsset.Rating.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAsset.Rating.rawValue(PHAsset.Rating)", { $0.rawValue } as @Sendable (PHAsset.Rating) -> Int)
    } else {
        try обработать("Photos.PHAsset.Rating.rawValue(PHAsset.Rating)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16521(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetBurstSelectionType.autoPick()", { PHAssetBurstSelectionType.autoPick } as @Sendable () -> PHAssetBurstSelectionType)
    } else {
        try обработать("Photos.PHAssetBurstSelectionType.autoPick()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetBurstSelectionType.rawValue(PHAssetBurstSelectionType)", { $0.rawValue } as @Sendable (PHAssetBurstSelectionType) -> UInt)
    } else {
        try обработать("Photos.PHAssetBurstSelectionType.rawValue(PHAssetBurstSelectionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16524(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetBurstSelectionType.init(rawValue:UInt)", { PHAssetBurstSelectionType(rawValue: $0) } as @Sendable (UInt) -> PHAssetBurstSelectionType)
    } else {
        try обработать("Photos.PHAssetBurstSelectionType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetBurstSelectionType.rawValue(PHAssetBurstSelectionType)", { $0.rawValue } as @Sendable (PHAssetBurstSelectionType) -> UInt)
    } else {
        try обработать("Photos.PHAssetBurstSelectionType.rawValue(PHAssetBurstSelectionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16527(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionSubtype.albumCloudShared()", { PHAssetCollectionSubtype.albumCloudShared } as @Sendable () -> PHAssetCollectionSubtype)
    } else {
        try обработать("Photos.PHAssetCollectionSubtype.albumCloudShared()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionSubtype.rawValue(PHAssetCollectionSubtype)", { $0.rawValue } as @Sendable (PHAssetCollectionSubtype) -> Int)
    } else {
        try обработать("Photos.PHAssetCollectionSubtype.rawValue(PHAssetCollectionSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16530(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionSubtype.init(rawValue:Int)", { PHAssetCollectionSubtype(rawValue: $0) } as @Sendable (Int) -> PHAssetCollectionSubtype?)
    } else {
        try обработать("Photos.PHAssetCollectionSubtype.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionSubtype.rawValue(PHAssetCollectionSubtype)", { $0.rawValue } as @Sendable (PHAssetCollectionSubtype) -> Int)
    } else {
        try обработать("Photos.PHAssetCollectionSubtype.rawValue(PHAssetCollectionSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16533(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionType.album()", { PHAssetCollectionType.album } as @Sendable () -> PHAssetCollectionType)
    } else {
        try обработать("Photos.PHAssetCollectionType.album()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionType.rawValue(PHAssetCollectionType)", { $0.rawValue } as @Sendable (PHAssetCollectionType) -> Int)
    } else {
        try обработать("Photos.PHAssetCollectionType.rawValue(PHAssetCollectionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16536(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionType.init(rawValue:Int)", { PHAssetCollectionType(rawValue: $0) } as @Sendable (Int) -> PHAssetCollectionType?)
    } else {
        try обработать("Photos.PHAssetCollectionType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetCollectionType.rawValue(PHAssetCollectionType)", { $0.rawValue } as @Sendable (PHAssetCollectionType) -> Int)
    } else {
        try обработать("Photos.PHAssetCollectionType.rawValue(PHAssetCollectionType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16539(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetEditOperation.content()", { PHAssetEditOperation.content } as @Sendable () -> PHAssetEditOperation)
    } else {
        try обработать("Photos.PHAssetEditOperation.content()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetEditOperation.rawValue(PHAssetEditOperation)", { $0.rawValue } as @Sendable (PHAssetEditOperation) -> Int)
    } else {
        try обработать("Photos.PHAssetEditOperation.rawValue(PHAssetEditOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16542(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetEditOperation.init(rawValue:Int)", { PHAssetEditOperation(rawValue: $0) } as @Sendable (Int) -> PHAssetEditOperation?)
    } else {
        try обработать("Photos.PHAssetEditOperation.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetEditOperation.rawValue(PHAssetEditOperation)", { $0.rawValue } as @Sendable (PHAssetEditOperation) -> Int)
    } else {
        try обработать("Photos.PHAssetEditOperation.rawValue(PHAssetEditOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16545(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaSubtype.photoAnimation()", { PHAssetMediaSubtype.photoAnimation } as @Sendable () -> PHAssetMediaSubtype)
    } else {
        try обработать("Photos.PHAssetMediaSubtype.photoAnimation()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaSubtype.rawValue(PHAssetMediaSubtype)", { $0.rawValue } as @Sendable (PHAssetMediaSubtype) -> UInt)
    } else {
        try обработать("Photos.PHAssetMediaSubtype.rawValue(PHAssetMediaSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16548(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaSubtype.init(rawValue:UInt)", { PHAssetMediaSubtype(rawValue: $0) } as @Sendable (UInt) -> PHAssetMediaSubtype)
    } else {
        try обработать("Photos.PHAssetMediaSubtype.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaSubtype.rawValue(PHAssetMediaSubtype)", { $0.rawValue } as @Sendable (PHAssetMediaSubtype) -> UInt)
    } else {
        try обработать("Photos.PHAssetMediaSubtype.rawValue(PHAssetMediaSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16551(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaType.audio()", { PHAssetMediaType.audio } as @Sendable () -> PHAssetMediaType)
    } else {
        try обработать("Photos.PHAssetMediaType.audio()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaType.rawValue(PHAssetMediaType)", { $0.rawValue } as @Sendable (PHAssetMediaType) -> Int)
    } else {
        try обработать("Photos.PHAssetMediaType.rawValue(PHAssetMediaType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16554(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaType.init(rawValue:Int)", { PHAssetMediaType(rawValue: $0) } as @Sendable (Int) -> PHAssetMediaType?)
    } else {
        try обработать("Photos.PHAssetMediaType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetMediaType.rawValue(PHAssetMediaType)", { $0.rawValue } as @Sendable (PHAssetMediaType) -> Int)
    } else {
        try обработать("Photos.PHAssetMediaType.rawValue(PHAssetMediaType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16557(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceType.adjustmentBasePairedVideo()", { PHAssetResourceType.adjustmentBasePairedVideo } as @Sendable () -> PHAssetResourceType)
    } else {
        try обработать("Photos.PHAssetResourceType.adjustmentBasePairedVideo()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceType.rawValue(PHAssetResourceType)", { $0.rawValue } as @Sendable (PHAssetResourceType) -> Int)
    } else {
        try обработать("Photos.PHAssetResourceType.rawValue(PHAssetResourceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16560(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceType.init(rawValue:Int)", { PHAssetResourceType(rawValue: $0) } as @Sendable (Int) -> PHAssetResourceType?)
    } else {
        try обработать("Photos.PHAssetResourceType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceType.rawValue(PHAssetResourceType)", { $0.rawValue } as @Sendable (PHAssetResourceType) -> Int)
    } else {
        try обработать("Photos.PHAssetResourceType.rawValue(PHAssetResourceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16563(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.Action.acknowledge()", { PHAssetResourceUploadJob.Action.acknowledge } as @Sendable () -> PHAssetResourceUploadJob.Action)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.Action.acknowledge()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.Action.rawValue(PHAssetResourceUploadJob.Action)", { $0.rawValue } as @Sendable (PHAssetResourceUploadJob.Action) -> Int)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.Action.rawValue(PHAssetResourceUploadJob.Action)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16566(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.Action.init(rawValue:Int)", { PHAssetResourceUploadJob.Action(rawValue: $0) } as @Sendable (Int) -> PHAssetResourceUploadJob.Action?)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.Action.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.Action.rawValue(PHAssetResourceUploadJob.Action)", { $0.rawValue } as @Sendable (PHAssetResourceUploadJob.Action) -> Int)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.Action.rawValue(PHAssetResourceUploadJob.Action)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16569(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.State.cancelled()", { PHAssetResourceUploadJob.State.cancelled } as @Sendable () -> PHAssetResourceUploadJob.State)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.State.cancelled()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.State.rawValue(PHAssetResourceUploadJob.State)", { $0.rawValue } as @Sendable (PHAssetResourceUploadJob.State) -> Int)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.State.rawValue(PHAssetResourceUploadJob.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16572(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.State.init(rawValue:Int)", { PHAssetResourceUploadJob.State(rawValue: $0) } as @Sendable (Int) -> PHAssetResourceUploadJob.State?)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.State.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetResourceUploadJob.State.rawValue(PHAssetResourceUploadJob.State)", { $0.rawValue } as @Sendable (PHAssetResourceUploadJob.State) -> Int)
    } else {
        try обработать("Photos.PHAssetResourceUploadJob.State.rawValue(PHAssetResourceUploadJob.State)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16575(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetSourceType.typeCloudShared()", { PHAssetSourceType.typeCloudShared } as @Sendable () -> PHAssetSourceType)
    } else {
        try обработать("Photos.PHAssetSourceType.typeCloudShared()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetSourceType.rawValue(PHAssetSourceType)", { $0.rawValue } as @Sendable (PHAssetSourceType) -> UInt)
    } else {
        try обработать("Photos.PHAssetSourceType.rawValue(PHAssetSourceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16578(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetSourceType.init(rawValue:UInt)", { PHAssetSourceType(rawValue: $0) } as @Sendable (UInt) -> PHAssetSourceType)
    } else {
        try обработать("Photos.PHAssetSourceType.init(rawValue:UInt)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAssetSourceType.rawValue(PHAssetSourceType)", { $0.rawValue } as @Sendable (PHAssetSourceType) -> UInt)
    } else {
        try обработать("Photos.PHAssetSourceType.rawValue(PHAssetSourceType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16581(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAuthorizationStatus.authorized()", { PHAuthorizationStatus.authorized } as @Sendable () -> PHAuthorizationStatus)
    } else {
        try обработать("Photos.PHAuthorizationStatus.authorized()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAuthorizationStatus.rawValue(PHAuthorizationStatus)", { $0.rawValue } as @Sendable (PHAuthorizationStatus) -> Int)
    } else {
        try обработать("Photos.PHAuthorizationStatus.rawValue(PHAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16584(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAuthorizationStatus.init(rawValue:Int)", { PHAuthorizationStatus(rawValue: $0) } as @Sendable (Int) -> PHAuthorizationStatus?)
    } else {
        try обработать("Photos.PHAuthorizationStatus.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHAuthorizationStatus.rawValue(PHAuthorizationStatus)", { $0.rawValue } as @Sendable (PHAuthorizationStatus) -> Int)
    } else {
        try обработать("Photos.PHAuthorizationStatus.rawValue(PHAuthorizationStatus)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16587(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHBackgroundResourceUploadProcessingResult.completed()", { PHBackgroundResourceUploadProcessingResult.completed } as @MainActor @Sendable () -> PHBackgroundResourceUploadProcessingResult)
    } else {
        try обработать("Photos.PHBackgroundResourceUploadProcessingResult.completed()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHBackgroundResourceUploadProcessingResult.rawValue(PHBackgroundResourceUploadProcessingResult)", { $0.rawValue } as @MainActor @Sendable (PHBackgroundResourceUploadProcessingResult) -> Int)
    } else {
        try обработать("Photos.PHBackgroundResourceUploadProcessingResult.rawValue(PHBackgroundResourceUploadProcessingResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16590(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHBackgroundResourceUploadProcessingResult.init(rawValue:Int)", { PHBackgroundResourceUploadProcessingResult(rawValue: $0) } as @MainActor @Sendable (Int) -> PHBackgroundResourceUploadProcessingResult?)
    } else {
        try обработать("Photos.PHBackgroundResourceUploadProcessingResult.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHBackgroundResourceUploadProcessingResult.rawValue(PHBackgroundResourceUploadProcessingResult)", { $0.rawValue } as @MainActor @Sendable (PHBackgroundResourceUploadProcessingResult) -> Int)
    } else {
        try обработать("Photos.PHBackgroundResourceUploadProcessingResult.rawValue(PHBackgroundResourceUploadProcessingResult)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16593(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionEditOperation.addContent()", { PHCollectionEditOperation.addContent } as @Sendable () -> PHCollectionEditOperation)
    } else {
        try обработать("Photos.PHCollectionEditOperation.addContent()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionEditOperation.rawValue(PHCollectionEditOperation)", { $0.rawValue } as @Sendable (PHCollectionEditOperation) -> Int)
    } else {
        try обработать("Photos.PHCollectionEditOperation.rawValue(PHCollectionEditOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16596(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionEditOperation.init(rawValue:Int)", { PHCollectionEditOperation(rawValue: $0) } as @Sendable (Int) -> PHCollectionEditOperation?)
    } else {
        try обработать("Photos.PHCollectionEditOperation.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionEditOperation.rawValue(PHCollectionEditOperation)", { $0.rawValue } as @Sendable (PHCollectionEditOperation) -> Int)
    } else {
        try обработать("Photos.PHCollectionEditOperation.rawValue(PHCollectionEditOperation)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16599(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListSubtype.any()", { PHCollectionListSubtype.any } as @Sendable () -> PHCollectionListSubtype)
    } else {
        try обработать("Photos.PHCollectionListSubtype.any()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListSubtype.rawValue(PHCollectionListSubtype)", { $0.rawValue } as @Sendable (PHCollectionListSubtype) -> Int)
    } else {
        try обработать("Photos.PHCollectionListSubtype.rawValue(PHCollectionListSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16602(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListSubtype.init(rawValue:Int)", { PHCollectionListSubtype(rawValue: $0) } as @Sendable (Int) -> PHCollectionListSubtype?)
    } else {
        try обработать("Photos.PHCollectionListSubtype.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListSubtype.rawValue(PHCollectionListSubtype)", { $0.rawValue } as @Sendable (PHCollectionListSubtype) -> Int)
    } else {
        try обработать("Photos.PHCollectionListSubtype.rawValue(PHCollectionListSubtype)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16605(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListType.folder()", { PHCollectionListType.folder } as @Sendable () -> PHCollectionListType)
    } else {
        try обработать("Photos.PHCollectionListType.folder()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListType.rawValue(PHCollectionListType)", { $0.rawValue } as @Sendable (PHCollectionListType) -> Int)
    } else {
        try обработать("Photos.PHCollectionListType.rawValue(PHCollectionListType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16608(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListType.init(rawValue:Int)", { PHCollectionListType(rawValue: $0) } as @Sendable (Int) -> PHCollectionListType?)
    } else {
        try обработать("Photos.PHCollectionListType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHCollectionListType.rawValue(PHCollectionListType)", { $0.rawValue } as @Sendable (PHCollectionListType) -> Int)
    } else {
        try обработать("Photos.PHCollectionListType.rawValue(PHCollectionListType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16611(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageContentMode.aspectFill()", { PHImageContentMode.aspectFill } as @Sendable () -> PHImageContentMode)
    } else {
        try обработать("Photos.PHImageContentMode.aspectFill()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageContentMode.rawValue(PHImageContentMode)", { $0.rawValue } as @Sendable (PHImageContentMode) -> Int)
    } else {
        try обработать("Photos.PHImageContentMode.rawValue(PHImageContentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16614(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageContentMode.init(rawValue:Int)", { PHImageContentMode(rawValue: $0) } as @Sendable (Int) -> PHImageContentMode?)
    } else {
        try обработать("Photos.PHImageContentMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageContentMode.rawValue(PHImageContentMode)", { $0.rawValue } as @Sendable (PHImageContentMode) -> Int)
    } else {
        try обработать("Photos.PHImageContentMode.rawValue(PHImageContentMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16617(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsDeliveryMode.fastFormat()", { PHImageRequestOptionsDeliveryMode.fastFormat } as @Sendable () -> PHImageRequestOptionsDeliveryMode)
    } else {
        try обработать("Photos.PHImageRequestOptionsDeliveryMode.fastFormat()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsDeliveryMode.rawValue(PHImageRequestOptionsDeliveryMode)", { $0.rawValue } as @Sendable (PHImageRequestOptionsDeliveryMode) -> Int)
    } else {
        try обработать("Photos.PHImageRequestOptionsDeliveryMode.rawValue(PHImageRequestOptionsDeliveryMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16620(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsDeliveryMode.init(rawValue:Int)", { PHImageRequestOptionsDeliveryMode(rawValue: $0) } as @Sendable (Int) -> PHImageRequestOptionsDeliveryMode?)
    } else {
        try обработать("Photos.PHImageRequestOptionsDeliveryMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsDeliveryMode.rawValue(PHImageRequestOptionsDeliveryMode)", { $0.rawValue } as @Sendable (PHImageRequestOptionsDeliveryMode) -> Int)
    } else {
        try обработать("Photos.PHImageRequestOptionsDeliveryMode.rawValue(PHImageRequestOptionsDeliveryMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16623(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsResizeMode.exact()", { PHImageRequestOptionsResizeMode.exact } as @Sendable () -> PHImageRequestOptionsResizeMode)
    } else {
        try обработать("Photos.PHImageRequestOptionsResizeMode.exact()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsResizeMode.rawValue(PHImageRequestOptionsResizeMode)", { $0.rawValue } as @Sendable (PHImageRequestOptionsResizeMode) -> Int)
    } else {
        try обработать("Photos.PHImageRequestOptionsResizeMode.rawValue(PHImageRequestOptionsResizeMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16626(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsResizeMode.init(rawValue:Int)", { PHImageRequestOptionsResizeMode(rawValue: $0) } as @Sendable (Int) -> PHImageRequestOptionsResizeMode?)
    } else {
        try обработать("Photos.PHImageRequestOptionsResizeMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsResizeMode.rawValue(PHImageRequestOptionsResizeMode)", { $0.rawValue } as @Sendable (PHImageRequestOptionsResizeMode) -> Int)
    } else {
        try обработать("Photos.PHImageRequestOptionsResizeMode.rawValue(PHImageRequestOptionsResizeMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16629(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsVersion.current()", { PHImageRequestOptionsVersion.current } as @Sendable () -> PHImageRequestOptionsVersion)
    } else {
        try обработать("Photos.PHImageRequestOptionsVersion.current()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsVersion.rawValue(PHImageRequestOptionsVersion)", { $0.rawValue } as @Sendable (PHImageRequestOptionsVersion) -> Int)
    } else {
        try обработать("Photos.PHImageRequestOptionsVersion.rawValue(PHImageRequestOptionsVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16632(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsVersion.init(rawValue:Int)", { PHImageRequestOptionsVersion(rawValue: $0) } as @Sendable (Int) -> PHImageRequestOptionsVersion?)
    } else {
        try обработать("Photos.PHImageRequestOptionsVersion.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHImageRequestOptionsVersion.rawValue(PHImageRequestOptionsVersion)", { $0.rawValue } as @Sendable (PHImageRequestOptionsVersion) -> Int)
    } else {
        try обработать("Photos.PHImageRequestOptionsVersion.rawValue(PHImageRequestOptionsVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16635(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoEditingErrorCode.init(rawValue:Int)", { PHLivePhotoEditingErrorCode(rawValue: $0) } as @Sendable (Int) -> PHLivePhotoEditingErrorCode?)
    } else {
        try обработать("Photos.PHLivePhotoEditingErrorCode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoEditingErrorCode.rawValue(PHLivePhotoEditingErrorCode)", { $0.rawValue } as @Sendable (PHLivePhotoEditingErrorCode) -> Int)
    } else {
        try обработать("Photos.PHLivePhotoEditingErrorCode.rawValue(PHLivePhotoEditingErrorCode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16638(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoEditingOption.shouldRenderAtPlaybackTime()", { PHLivePhotoEditingOption.shouldRenderAtPlaybackTime } as @Sendable () -> PHLivePhotoEditingOption)
    } else {
        try обработать("Photos.PHLivePhotoEditingOption.shouldRenderAtPlaybackTime()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoEditingOption.rawValue(PHLivePhotoEditingOption)", { $0.rawValue } as @Sendable (PHLivePhotoEditingOption) -> String)
    } else {
        try обработать("Photos.PHLivePhotoEditingOption.rawValue(PHLivePhotoEditingOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16641(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoEditingOption.init(rawValue:String)", { PHLivePhotoEditingOption(rawValue: $0) } as @Sendable (String) -> PHLivePhotoEditingOption)
    } else {
        try обработать("Photos.PHLivePhotoEditingOption.init(rawValue:String)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoEditingOption.rawValue(PHLivePhotoEditingOption)", { $0.rawValue } as @Sendable (PHLivePhotoEditingOption) -> String)
    } else {
        try обработать("Photos.PHLivePhotoEditingOption.rawValue(PHLivePhotoEditingOption)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16644(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoFrameType.photo()", { PHLivePhotoFrameType.photo } as @Sendable () -> PHLivePhotoFrameType)
    } else {
        try обработать("Photos.PHLivePhotoFrameType.photo()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoFrameType.rawValue(PHLivePhotoFrameType)", { $0.rawValue } as @Sendable (PHLivePhotoFrameType) -> Int)
    } else {
        try обработать("Photos.PHLivePhotoFrameType.rawValue(PHLivePhotoFrameType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16647(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoFrameType.init(rawValue:Int)", { PHLivePhotoFrameType(rawValue: $0) } as @Sendable (Int) -> PHLivePhotoFrameType?)
    } else {
        try обработать("Photos.PHLivePhotoFrameType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHLivePhotoFrameType.rawValue(PHLivePhotoFrameType)", { $0.rawValue } as @Sendable (PHLivePhotoFrameType) -> Int)
    } else {
        try обработать("Photos.PHLivePhotoFrameType.rawValue(PHLivePhotoFrameType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16650(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHObjectType.asset()", { PHObjectType.asset } as @Sendable () -> PHObjectType)
    } else {
        try обработать("Photos.PHObjectType.asset()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHObjectType.rawValue(PHObjectType)", { $0.rawValue } as @Sendable (PHObjectType) -> Int)
    } else {
        try обработать("Photos.PHObjectType.rawValue(PHObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16653(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHObjectType.init(rawValue:Int)", { PHObjectType(rawValue: $0) } as @Sendable (Int) -> PHObjectType?)
    } else {
        try обработать("Photos.PHObjectType.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHObjectType.rawValue(PHObjectType)", { $0.rawValue } as @Sendable (PHObjectType) -> Int)
    } else {
        try обработать("Photos.PHObjectType.rawValue(PHObjectType)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16656(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHPhotosError.Code.accessRestricted()", { PHPhotosError.Code.accessRestricted } as @Sendable () -> PHPhotosError.Code)
    } else {
        try обработать("Photos.PHPhotosError.Code.accessRestricted()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHPhotosError.Code.rawValue(PHPhotosError.Code)", { $0.rawValue } as @Sendable (PHPhotosError.Code) -> Int)
    } else {
        try обработать("Photos.PHPhotosError.Code.rawValue(PHPhotosError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16659(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHPhotosError.Code.init(rawValue:Int)", { PHPhotosError.Code(rawValue: $0) } as @Sendable (Int) -> PHPhotosError.Code?)
    } else {
        try обработать("Photos.PHPhotosError.Code.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHPhotosError.Code.rawValue(PHPhotosError.Code)", { $0.rawValue } as @Sendable (PHPhotosError.Code) -> Int)
    } else {
        try обработать("Photos.PHPhotosError.Code.rawValue(PHPhotosError.Code)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16662(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsDeliveryMode.automatic()", { PHVideoRequestOptionsDeliveryMode.automatic } as @Sendable () -> PHVideoRequestOptionsDeliveryMode)
    } else {
        try обработать("Photos.PHVideoRequestOptionsDeliveryMode.automatic()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsDeliveryMode.rawValue(PHVideoRequestOptionsDeliveryMode)", { $0.rawValue } as @Sendable (PHVideoRequestOptionsDeliveryMode) -> Int)
    } else {
        try обработать("Photos.PHVideoRequestOptionsDeliveryMode.rawValue(PHVideoRequestOptionsDeliveryMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16665(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsDeliveryMode.init(rawValue:Int)", { PHVideoRequestOptionsDeliveryMode(rawValue: $0) } as @Sendable (Int) -> PHVideoRequestOptionsDeliveryMode?)
    } else {
        try обработать("Photos.PHVideoRequestOptionsDeliveryMode.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsDeliveryMode.rawValue(PHVideoRequestOptionsDeliveryMode)", { $0.rawValue } as @Sendable (PHVideoRequestOptionsDeliveryMode) -> Int)
    } else {
        try обработать("Photos.PHVideoRequestOptionsDeliveryMode.rawValue(PHVideoRequestOptionsDeliveryMode)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16668(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsVersion.current()", { PHVideoRequestOptionsVersion.current } as @Sendable () -> PHVideoRequestOptionsVersion)
    } else {
        try обработать("Photos.PHVideoRequestOptionsVersion.current()") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsVersion.rawValue(PHVideoRequestOptionsVersion)", { $0.rawValue } as @Sendable (PHVideoRequestOptionsVersion) -> Int)
    } else {
        try обработать("Photos.PHVideoRequestOptionsVersion.rawValue(PHVideoRequestOptionsVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
@MainActor func часть16671(_ память: inout ПамятьAPI) throws {
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsVersion.init(rawValue:Int)", { PHVideoRequestOptionsVersion(rawValue: $0) } as @Sendable (Int) -> PHVideoRequestOptionsVersion?)
    } else {
        try обработать("Photos.PHVideoRequestOptionsVersion.init(rawValue:Int)") { _ in throw ПамятьAPI.Отказ.имя }
    }
    if #available(macOS 27.3, *) {
        try выполнить(&память, "Photos.PHVideoRequestOptionsVersion.rawValue(PHVideoRequestOptionsVersion)", { $0.rawValue } as @Sendable (PHVideoRequestOptionsVersion) -> Int)
    } else {
        try обработать("Photos.PHVideoRequestOptionsVersion.rawValue(PHVideoRequestOptionsVersion)") { _ in throw ПамятьAPI.Отказ.имя }
    }
}
