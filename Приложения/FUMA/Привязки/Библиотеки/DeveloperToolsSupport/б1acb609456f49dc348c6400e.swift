// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import DeveloperToolsSupport
import Foundation

extension КаталогAPI {
    mutating func б1acb609456f49dc348c6400e() {
        часть0()
    }

    private mutating func часть0() {
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildArray([[PreviewCamera]])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildArray($0) } as @Sendable ([[PreviewCamera]]) -> [PreviewCamera]", { PreviewCameraBuilder.buildArray($0) } as @Sendable ([[PreviewCamera]]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildExpression(PreviewCamera)", "[PreviewCamera]", "{ PreviewCameraBuilder.buildExpression($0) } as @Sendable (PreviewCamera) -> [PreviewCamera]", { PreviewCameraBuilder.buildExpression($0) } as @Sendable (PreviewCamera) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildExpression([PreviewCamera])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildExpression($0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera]", { PreviewCameraBuilder.buildExpression($0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildPartialBlock(accumulated:[PreviewCamera],next:[PreviewCamera])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildPartialBlock(accumulated: $0, next: $1) } as @Sendable ([PreviewCamera], [PreviewCamera]) -> [PreviewCamera]", { PreviewCameraBuilder.buildPartialBlock(accumulated: $0, next: $1) } as @Sendable ([PreviewCamera], [PreviewCamera]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewCameraBuilder.buildPartialBlock(first:[PreviewCamera])", "[PreviewCamera]", "{ PreviewCameraBuilder.buildPartialBlock(first: $0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera]", { PreviewCameraBuilder.buildPartialBlock(first: $0) } as @Sendable ([PreviewCamera]) -> [PreviewCamera])
        добавить("DeveloperToolsSupport.PreviewLayout.fixed3D(width:CGFloat,height:CGFloat,depth:CGFloat)", "PreviewLayout", "{ PreviewLayout.fixed3D(width: $0, height: $1, depth: $2) } as @Sendable (CGFloat, CGFloat, CGFloat) -> PreviewLayout", { PreviewLayout.fixed3D(width: $0, height: $1, depth: $2) } as @Sendable (CGFloat, CGFloat, CGFloat) -> PreviewLayout)
    }
}
