// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeveloperToolsSupport
import Foundation

extension КаталогAPI {
    mutating func модуль160() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeveloperToolsSupport.ColorResource.!=(ColorResource,ColorResource)", "Bool", "{ $0 != $1 } as @Sendable (ColorResource, ColorResource) -> Bool", { $0 != $1 } as @Sendable (ColorResource, ColorResource) -> Bool)
        добавить("DeveloperToolsSupport.ColorResource.==(ColorResource,ColorResource)", "Bool", "{ $0 == $1 } as @Sendable (ColorResource, ColorResource) -> Bool", { $0 == $1 } as @Sendable (ColorResource, ColorResource) -> Bool)
        добавить("DeveloperToolsSupport.ColorResource.hashValue(ColorResource)", "Int", "{ $0.hashValue } as @Sendable (ColorResource) -> Int", { $0.hashValue } as @Sendable (ColorResource) -> Int)
        добавить("DeveloperToolsSupport.ImageResource.!=(ImageResource,ImageResource)", "Bool", "{ $0 != $1 } as @Sendable (ImageResource, ImageResource) -> Bool", { $0 != $1 } as @Sendable (ImageResource, ImageResource) -> Bool)
        добавить("DeveloperToolsSupport.ImageResource.==(ImageResource,ImageResource)", "Bool", "{ $0 == $1 } as @Sendable (ImageResource, ImageResource) -> Bool", { $0 == $1 } as @Sendable (ImageResource, ImageResource) -> Bool)
        добавить("DeveloperToolsSupport.ImageResource.hashValue(ImageResource)", "Int", "{ $0.hashValue } as @Sendable (ImageResource) -> Int", { $0.hashValue } as @Sendable (ImageResource) -> Int)
        добавить("DeveloperToolsSupport.LibraryContentBuilder.buildExpression(LibraryItem)", "[LibraryItem]", "{ LibraryContentBuilder.buildExpression($0) } as @MainActor @Sendable (LibraryItem) -> [LibraryItem]", { LibraryContentBuilder.buildExpression($0) } as @MainActor @Sendable (LibraryItem) -> [LibraryItem], главныйАктор: true)
        добавить("DeveloperToolsSupport.LibraryContentBuilder.buildExpression([LibraryItem])", "[LibraryItem]", "{ LibraryContentBuilder.buildExpression($0) } as @MainActor @Sendable ([LibraryItem]) -> [LibraryItem]", { LibraryContentBuilder.buildExpression($0) } as @MainActor @Sendable ([LibraryItem]) -> [LibraryItem], главныйАктор: true)
        добавить("DeveloperToolsSupport.LibraryItem.Category.control()", "LibraryItem.Category", "{ LibraryItem.Category.control } as @MainActor @Sendable () -> LibraryItem.Category", { LibraryItem.Category.control } as @MainActor @Sendable () -> LibraryItem.Category, главныйАктор: true)
        добавить("DeveloperToolsSupport.LibraryItem.Category.effect()", "LibraryItem.Category", "{ LibraryItem.Category.effect } as @MainActor @Sendable () -> LibraryItem.Category", { LibraryItem.Category.effect } as @MainActor @Sendable () -> LibraryItem.Category, главныйАктор: true)
        добавить("DeveloperToolsSupport.LibraryItem.Category.layout()", "LibraryItem.Category", "{ LibraryItem.Category.layout } as @MainActor @Sendable () -> LibraryItem.Category", { LibraryItem.Category.layout } as @MainActor @Sendable () -> LibraryItem.Category, главныйАктор: true)
        добавить("DeveloperToolsSupport.LibraryItem.Category.other()", "LibraryItem.Category", "{ LibraryItem.Category.other } as @MainActor @Sendable () -> LibraryItem.Category", { LibraryItem.Category.other } as @MainActor @Sendable () -> LibraryItem.Category, главныйАктор: true)
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildArray([[PreviewCamera]])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildArray($0) } as @Sendable ([[PreviewCamera]]) -> [PreviewCamera]", { PreviewCameraBuilder.buildArray($0) } as @Sendable ([[PreviewCamera]]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildExpression(PreviewCamera)", "[PreviewCamera]", "{ PreviewCameraBuilder.buildExpression($0) } as @Sendable (PreviewCamera) -> [PreviewCamera]", { PreviewCameraBuilder.buildExpression($0) } as @Sendable (PreviewCamera) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildExpression([PreviewCamera])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildExpression($0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera]", { PreviewCameraBuilder.buildExpression($0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildPartialBlock(accumulated:[PreviewCamera],next:[PreviewCamera])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildPartialBlock(accumulated: $0, next: $1) } as @Sendable ([PreviewCamera], [PreviewCamera]) -> [PreviewCamera]", { PreviewCameraBuilder.buildPartialBlock(accumulated: $0, next: $1) } as @Sendable ([PreviewCamera], [PreviewCamera]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildPartialBlock(first:[PreviewCamera])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildPartialBlock(first: $0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera]", { PreviewCameraBuilder.buildPartialBlock(first: $0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewLayout.device()", "PreviewLayout", "{ PreviewLayout.device } as @Sendable () -> PreviewLayout", { PreviewLayout.device } as @Sendable () -> PreviewLayout)
        добавить("DeveloperToolsSupport.PreviewLayout.fixed(width:CGFloat,height:CGFloat)", "PreviewLayout", "{ PreviewLayout.fixed(width: $0, height: $1) } as @Sendable (CGFloat, CGFloat) -> PreviewLayout", { PreviewLayout.fixed(width: $0, height: $1) } as @Sendable (CGFloat, CGFloat) -> PreviewLayout)
        добавить("DeveloperToolsSupport.PreviewLayout.fixed3D(width:CGFloat,height:CGFloat,depth:CGFloat)", "PreviewLayout", "{ PreviewLayout.fixed3D(width: $0, height: $1, depth: $2) } as @Sendable (CGFloat, CGFloat, CGFloat) -> PreviewLayout", { PreviewLayout.fixed3D(width: $0, height: $1, depth: $2) } as @Sendable (CGFloat, CGFloat, CGFloat) -> PreviewLayout)
        добавить("DeveloperToolsSupport.PreviewLayout.sizeThatFits()", "PreviewLayout", "{ PreviewLayout.sizeThatFits } as @Sendable () -> PreviewLayout", { PreviewLayout.sizeThatFits } as @Sendable () -> PreviewLayout)
        добавить("DeveloperToolsSupport.PreviewUnavailable.init()", "PreviewUnavailable", "{ PreviewUnavailable() } as @Sendable () -> PreviewUnavailable", { PreviewUnavailable() } as @Sendable () -> PreviewUnavailable)
        добавить("DeveloperToolsSupport.PreviewUnavailable.localizedDescription(PreviewUnavailable)", "String", "{ $0.localizedDescription } as @Sendable (PreviewUnavailable) -> String", { $0.localizedDescription } as @Sendable (PreviewUnavailable) -> String)
    }
}
