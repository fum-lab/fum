// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import MediaPlayer

extension КаталогAPI {
    mutating func б0df25862fea2baee805981c6() {
        часть0()
    }

    private mutating func часть0() {
        добавить("MediaPlayer.MPMediaPickerController.allowsPickingMultipleItems(MPMediaPickerController)", "Bool", "{ $0.allowsPickingMultipleItems } as @MainActor @Sendable (MPMediaPickerController) -> Bool", { $0.allowsPickingMultipleItems } as @MainActor @Sendable (MPMediaPickerController) -> Bool, главныйАктор: true)
        добавитьИзменение("MediaPlayer.MPMediaPickerController.allowsPickingMultipleItems(MPMediaPickerController,Bool) set", "Void", "{ $0.allowsPickingMultipleItems = $1 } as @MainActor @Sendable (inout MPMediaPickerController, Bool) -> Void", { $0.allowsPickingMultipleItems = $1 } as @MainActor @Sendable (inout MPMediaPickerController, Bool) -> Void, главныйАктор: true)
        добавить("MediaPlayer.MPMediaPickerController.init(mediaTypes:MPMediaType)", "MPMediaPickerController", "{ MPMediaPickerController(mediaTypes: $0) } as @MainActor @Sendable (MPMediaType) -> MPMediaPickerController", { MPMediaPickerController(mediaTypes: $0) } as @MainActor @Sendable (MPMediaType) -> MPMediaPickerController, главныйАктор: true)
        добавить("MediaPlayer.MPMediaPickerController.mediaTypes(MPMediaPickerController)", "MPMediaType", "{ $0.mediaTypes } as @MainActor @Sendable (MPMediaPickerController) -> MPMediaType", { $0.mediaTypes } as @MainActor @Sendable (MPMediaPickerController) -> MPMediaType, главныйАктор: true)
        добавить("MediaPlayer.MPMediaPickerController.prompt(MPMediaPickerController)", "String?", "{ $0.prompt } as @MainActor @Sendable (MPMediaPickerController) -> String?", { $0.prompt } as @MainActor @Sendable (MPMediaPickerController) -> String?, главныйАктор: true)
        добавитьИзменение("MediaPlayer.MPMediaPickerController.prompt(MPMediaPickerController,String?) set", "Void", "{ $0.prompt = $1 } as @MainActor @Sendable (inout MPMediaPickerController, String?) -> Void", { $0.prompt = $1 } as @MainActor @Sendable (inout MPMediaPickerController, String?) -> Void, главныйАктор: true)
        добавить("MediaPlayer.MPMediaPickerController.showsCloudItems(MPMediaPickerController)", "Bool", "{ $0.showsCloudItems } as @MainActor @Sendable (MPMediaPickerController) -> Bool", { $0.showsCloudItems } as @MainActor @Sendable (MPMediaPickerController) -> Bool, главныйАктор: true)
        добавитьИзменение("MediaPlayer.MPMediaPickerController.showsCloudItems(MPMediaPickerController,Bool) set", "Void", "{ $0.showsCloudItems = $1 } as @MainActor @Sendable (inout MPMediaPickerController, Bool) -> Void", { $0.showsCloudItems = $1 } as @MainActor @Sendable (inout MPMediaPickerController, Bool) -> Void, главныйАктор: true)
        добавить("MediaPlayer.MPMediaPickerController.showsItemsWithProtectedAssets(MPMediaPickerController)", "Bool", "{ $0.showsItemsWithProtectedAssets } as @MainActor @Sendable (MPMediaPickerController) -> Bool", { $0.showsItemsWithProtectedAssets } as @MainActor @Sendable (MPMediaPickerController) -> Bool, главныйАктор: true)
        добавитьИзменение("MediaPlayer.MPMediaPickerController.showsItemsWithProtectedAssets(MPMediaPickerController,Bool) set", "Void", "{ $0.showsItemsWithProtectedAssets = $1 } as @MainActor @Sendable (inout MPMediaPickerController, Bool) -> Void", { $0.showsItemsWithProtectedAssets = $1 } as @MainActor @Sendable (inout MPMediaPickerController, Bool) -> Void, главныйАктор: true)
    }
}
