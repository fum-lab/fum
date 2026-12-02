// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import SystemExtensions

extension КаталогAPI {
    mutating func бaf28b5ccdd4272e73dbef833() {
        часть0()
    }

    private mutating func часть0() {
        добавить("SystemExtensions.OSSystemExtensionsWorkspace.systemExtensions(OSSystemExtensionsWorkspace,String) throws", "Set<OSSystemExtensionProperties>", "{ try $0.systemExtensions(forApplicationWithBundleID: $1) } as @MainActor @Sendable (OSSystemExtensionsWorkspace, String) throws -> Set<OSSystemExtensionProperties>", { try $0.systemExtensions(forApplicationWithBundleID: $1) } as @MainActor @Sendable (OSSystemExtensionsWorkspace, String) throws -> Set<OSSystemExtensionProperties>, главныйАктор: true)
    }
}
