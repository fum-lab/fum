// @generated привязки-VZ.sh | Правьте выпуск SDK или сценарий генерации.
#if compiler(>=6.4) && canImport(AccessoryAccess)
// Создано генератором фум-привязки из карточек API.
import AppKit
import Foundation
import Virtualization

@available(macOS 27.3, *)

extension КаталогAPI {
    mutating func модуль794() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Virtualization.VZMacGraphicsDisplayConfiguration.init(for:AppKit.NSScreen,sizeInPoints:Foundation.NSSize)", "VZMacGraphicsDisplayConfiguration", "{ VZMacGraphicsDisplayConfiguration(for: $0, sizeInPoints: $1) } as @MainActor @Sendable (AppKit.NSScreen, Foundation.NSSize) -> VZMacGraphicsDisplayConfiguration", { VZMacGraphicsDisplayConfiguration(for: $0, sizeInPoints: $1) } as @MainActor @Sendable (AppKit.NSScreen, Foundation.NSSize) -> VZMacGraphicsDisplayConfiguration, зависимости: ["AppKit"], главныйАктор: true)
    }
}
#endif
