// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import CoreImage
import Foundation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func бdabe81c034facbc82d9de5a1_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreImage.CIContext.offlineGPUCount()", "UInt32", "{ CIContext.offlineGPUCount() } as @Sendable () -> UInt32", { CIContext.offlineGPUCount() } as @Sendable () -> UInt32)
        добавить("CoreImage.CIContext.reclaimResources(CIContext)", "Void", "{ $0.reclaimResources() } as @Sendable (CIContext) -> Void", { $0.reclaimResources() } as @Sendable (CIContext) -> Void)
        добавить("CoreImage.CIFilter.isEnabled(CIFilter)", "Bool", "{ $0.isEnabled } as @MainActor @Sendable (CIFilter) -> Bool", { $0.isEnabled } as @MainActor @Sendable (CIFilter) -> Bool, главныйАктор: true)
        добавитьИзменение("CoreImage.CIFilter.isEnabled(CIFilter,Bool) set", "Void", "{ $0.isEnabled = $1 } as @MainActor @Sendable (inout CIFilter, Bool) -> Void", { $0.isEnabled = $1 } as @MainActor @Sendable (inout CIFilter, Bool) -> Void, главныйАктор: true)
        добавить("CoreImage.CIFilterGenerator.filter(CIFilterGenerator)", "CIFilter", "{ $0.filter() } as @MainActor @Sendable (CIFilterGenerator) -> CIFilter", { $0.filter() } as @MainActor @Sendable (CIFilterGenerator) -> CIFilter, главныйАктор: true)
        добавить("CoreImage.CIFilterGenerator.init(coder:Foundation.NSCoder)", "CIFilterGenerator?", "{ CIFilterGenerator(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CIFilterGenerator?", { CIFilterGenerator(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> CIFilterGenerator?, главныйАктор: true)
        добавить("CoreImage.CIFilterGenerator.init(contentsOf:Foundation.URL)", "CIFilterGenerator?", "{ CIFilterGenerator(contentsOf: $0) } as @MainActor @Sendable (Foundation.URL) -> CIFilterGenerator?", { CIFilterGenerator(contentsOf: $0) } as @MainActor @Sendable (Foundation.URL) -> CIFilterGenerator?, главныйАктор: true)
        добавить("CoreImage.CIFilterGenerator.registerFilterName(CIFilterGenerator,String)", "Void", "{ $0.registerFilterName($1) } as @MainActor @Sendable (CIFilterGenerator, String) -> Void", { $0.registerFilterName($1) } as @MainActor @Sendable (CIFilterGenerator, String) -> Void, главныйАктор: true)
        добавить("CoreImage.CIFilterGenerator.removeExportedKey(CIFilterGenerator,String)", "Void", "{ $0.removeExportedKey($1) } as @MainActor @Sendable (CIFilterGenerator, String) -> Void", { $0.removeExportedKey($1) } as @MainActor @Sendable (CIFilterGenerator, String) -> Void, главныйАктор: true)
        добавить("CoreImage.CIFilterGenerator.write(CIFilterGenerator,Foundation.URL,Bool)", "Bool", "{ $0.write(to: $1, atomically: $2) } as @MainActor @Sendable (CIFilterGenerator, Foundation.URL, Bool) -> Bool", { $0.write(to: $1, atomically: $2) } as @MainActor @Sendable (CIFilterGenerator, Foundation.URL, Bool) -> Bool, главныйАктор: true)
        добавить("CoreImage.CIImage.definition(CIImage)", "CIFilterShape", "{ $0.definition } as @MainActor @Sendable (CIImage) -> CIFilterShape", { $0.definition } as @MainActor @Sendable (CIImage) -> CIFilterShape, главныйАктор: true)
        добавить("CoreImage.CIPlugIn.loadNonExecutablePlugIns()", "Void", "{ CIPlugIn.loadNonExecutablePlugIns() } as @Sendable () -> Void", { CIPlugIn.loadNonExecutablePlugIns() } as @Sendable () -> Void)
        добавить("CoreImage.kCIApplyOptionColorSpace() get", "String", "{ CoreImage.kCIApplyOptionColorSpace } as @Sendable () -> String", { CoreImage.kCIApplyOptionColorSpace } as @Sendable () -> String)
        добавить("CoreImage.kCIApplyOptionDefinition() get", "String", "{ CoreImage.kCIApplyOptionDefinition } as @Sendable () -> String", { CoreImage.kCIApplyOptionDefinition } as @Sendable () -> String)
        добавить("CoreImage.kCIApplyOptionExtent() get", "String", "{ CoreImage.kCIApplyOptionExtent } as @Sendable () -> String", { CoreImage.kCIApplyOptionExtent } as @Sendable () -> String)
        добавить("CoreImage.kCIApplyOptionUserInfo() get", "String", "{ CoreImage.kCIApplyOptionUserInfo } as @Sendable () -> String", { CoreImage.kCIApplyOptionUserInfo } as @Sendable () -> String)
        добавить("CoreImage.kCIFilterGeneratorExportedKey() get", "String", "{ CoreImage.kCIFilterGeneratorExportedKey } as @Sendable () -> String", { CoreImage.kCIFilterGeneratorExportedKey } as @Sendable () -> String)
        добавить("CoreImage.kCIFilterGeneratorExportedKeyName() get", "String", "{ CoreImage.kCIFilterGeneratorExportedKeyName } as @Sendable () -> String", { CoreImage.kCIFilterGeneratorExportedKeyName } as @Sendable () -> String)
        добавить("CoreImage.kCIFilterGeneratorExportedKeyTargetObject() get", "String", "{ CoreImage.kCIFilterGeneratorExportedKeyTargetObject } as @Sendable () -> String", { CoreImage.kCIFilterGeneratorExportedKeyTargetObject } as @Sendable () -> String)
    }
}
#endif
