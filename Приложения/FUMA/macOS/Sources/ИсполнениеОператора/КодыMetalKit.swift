// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if compiler(>=6.4) && canImport(AccessoryAccess) && arch(arm64)
// Создано генератором фум-привязки из карточек API.
import Foundation
import MetalKit

extension КаталогAPI {
    @available(macOS 27.3, *)
    mutating func подключитьКодыMetalKit() {
        часть0()
    }

    @available(macOS 27.3, *)
    private mutating func часть0() {
        добавить("MetalKit.MTKModelError.rawValue(MTKModelError)", "String", "{ $0.rawValue } as @Sendable (MTKModelError) -> String", { $0.rawValue } as @Sendable (MTKModelError) -> String)
        добавить("MetalKit.MTKTextureLoader.CubeLayout.rawValue(MTKTextureLoader.CubeLayout)", "String", "{ $0.rawValue } as @Sendable (MTKTextureLoader.CubeLayout) -> String", { $0.rawValue } as @Sendable (MTKTextureLoader.CubeLayout) -> String)
        добавить("MetalKit.MTKTextureLoader.Error.rawValue(MTKTextureLoader.Error)", "String", "{ $0.rawValue } as @Sendable (MTKTextureLoader.Error) -> String", { $0.rawValue } as @Sendable (MTKTextureLoader.Error) -> String)
        добавить("MetalKit.MTKTextureLoader.Option.rawValue(MTKTextureLoader.Option)", "String", "{ $0.rawValue } as @Sendable (MTKTextureLoader.Option) -> String", { $0.rawValue } as @Sendable (MTKTextureLoader.Option) -> String)
        добавить("MetalKit.MTKTextureLoader.Origin.rawValue(MTKTextureLoader.Origin)", "String", "{ $0.rawValue } as @Sendable (MTKTextureLoader.Origin) -> String", { $0.rawValue } as @Sendable (MTKTextureLoader.Origin) -> String)
    }
}
#endif
