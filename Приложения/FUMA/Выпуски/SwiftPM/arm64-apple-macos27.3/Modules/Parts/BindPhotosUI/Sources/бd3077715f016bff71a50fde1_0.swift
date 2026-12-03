// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import PhotosUI

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бd3077715f016bff71a50fde1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("PhotosUI.PHLivePhotoView.livePhotoBadgeView(PHLivePhotoView)", "AppKit.NSView?", "{ $0.livePhotoBadgeView } as @MainActor @Sendable (PHLivePhotoView) -> AppKit.NSView?", { $0.livePhotoBadgeView } as @MainActor @Sendable (PHLivePhotoView) -> AppKit.NSView?, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PhotosUI.PHProjectSectionContent.backgroundColor(PHProjectSectionContent)", "AppKit.NSColor?", "{ $0.backgroundColor } as @Sendable (PHProjectSectionContent) -> AppKit.NSColor?", { $0.backgroundColor } as @Sendable (PHProjectSectionContent) -> AppKit.NSColor?, зависимости: ["AppKit"])
        добавить("PhotosUI.PHProjectTypeDescription.image(PHProjectTypeDescription)", "AppKit.NSImage?", "{ $0.image } as @Sendable (PHProjectTypeDescription) -> AppKit.NSImage?", { $0.image } as @Sendable (PHProjectTypeDescription) -> AppKit.NSImage?, зависимости: ["AppKit"])
        добавить("PhotosUI.PHProjectTypeDescription.init(projectType:PHProjectType,title:String,attributedDescription:Foundation.NSAttributedString?,image:AppKit.NSImage?,canProvideSubtypes:Bool)", "PHProjectTypeDescription", "{ PHProjectTypeDescription(projectType: $0, title: $1, attributedDescription: $2, image: $3, canProvideSubtypes: $4) } as @MainActor @Sendable (PHProjectType, String, Foundation.NSAttributedString?, AppKit.NSImage?, Bool) -> PHProjectTypeDescription", { PHProjectTypeDescription(projectType: $0, title: $1, attributedDescription: $2, image: $3, canProvideSubtypes: $4) } as @MainActor @Sendable (PHProjectType, String, Foundation.NSAttributedString?, AppKit.NSImage?, Bool) -> PHProjectTypeDescription, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PhotosUI.PHProjectTypeDescription.init(projectType:PHProjectType,title:String,attributedDescription:Foundation.NSAttributedString?,image:AppKit.NSImage?,subtypeDescriptions:[PHProjectTypeDescription])", "PHProjectTypeDescription", "{ PHProjectTypeDescription(projectType: $0, title: $1, attributedDescription: $2, image: $3, subtypeDescriptions: $4) } as @MainActor @Sendable (PHProjectType, String, Foundation.NSAttributedString?, AppKit.NSImage?, [PHProjectTypeDescription]) -> PHProjectTypeDescription", { PHProjectTypeDescription(projectType: $0, title: $1, attributedDescription: $2, image: $3, subtypeDescriptions: $4) } as @MainActor @Sendable (PHProjectType, String, Foundation.NSAttributedString?, AppKit.NSImage?, [PHProjectTypeDescription]) -> PHProjectTypeDescription, зависимости: ["AppKit"], главныйАктор: true)
        добавить("PhotosUI.PHProjectTypeDescription.init(projectType:PHProjectType,title:String,description:String?,image:AppKit.NSImage?)", "PHProjectTypeDescription", "{ PHProjectTypeDescription(projectType: $0, title: $1, description: $2, image: $3) } as @Sendable (PHProjectType, String, String?, AppKit.NSImage?) -> PHProjectTypeDescription", { PHProjectTypeDescription(projectType: $0, title: $1, description: $2, image: $3) } as @Sendable (PHProjectType, String, String?, AppKit.NSImage?) -> PHProjectTypeDescription, зависимости: ["AppKit"])
        добавить("PhotosUI.PHProjectTypeDescription.init(projectType:PHProjectType,title:String,description:String?,image:AppKit.NSImage?,canProvideSubtypes:Bool)", "PHProjectTypeDescription", "{ PHProjectTypeDescription(projectType: $0, title: $1, description: $2, image: $3, canProvideSubtypes: $4) } as @Sendable (PHProjectType, String, String?, AppKit.NSImage?, Bool) -> PHProjectTypeDescription", { PHProjectTypeDescription(projectType: $0, title: $1, description: $2, image: $3, canProvideSubtypes: $4) } as @Sendable (PHProjectType, String, String?, AppKit.NSImage?, Bool) -> PHProjectTypeDescription, зависимости: ["AppKit"])
        добавить("PhotosUI.PHProjectTypeDescription.init(projectType:PHProjectType,title:String,description:String?,image:AppKit.NSImage?,subtypeDescriptions:[PHProjectTypeDescription])", "PHProjectTypeDescription", "{ PHProjectTypeDescription(projectType: $0, title: $1, description: $2, image: $3, subtypeDescriptions: $4) } as @Sendable (PHProjectType, String, String?, AppKit.NSImage?, [PHProjectTypeDescription]) -> PHProjectTypeDescription", { PHProjectTypeDescription(projectType: $0, title: $1, description: $2, image: $3, subtypeDescriptions: $4) } as @Sendable (PHProjectType, String, String?, AppKit.NSImage?, [PHProjectTypeDescription]) -> PHProjectTypeDescription, зависимости: ["AppKit"])
    }
}
#endif
