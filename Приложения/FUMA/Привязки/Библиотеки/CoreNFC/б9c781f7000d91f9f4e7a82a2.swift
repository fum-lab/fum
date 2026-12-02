// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreNFC
import Foundation
import UIKit

extension КаталогAPI {
    mutating func б9c781f7000d91f9f4e7a82a2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreNFC.NFCWindowSceneEvent.!=(NFCWindowSceneEvent,NFCWindowSceneEvent)", "Bool", "{ $0 != $1 } as @MainActor @Sendable (NFCWindowSceneEvent, NFCWindowSceneEvent) -> Bool", { $0 != $1 } as @MainActor @Sendable (NFCWindowSceneEvent, NFCWindowSceneEvent) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавить("CoreNFC.NFCWindowSceneEvent.==(NFCWindowSceneEvent,NFCWindowSceneEvent)", "Bool", "{ $0 == $1 } as @MainActor @Sendable (NFCWindowSceneEvent, NFCWindowSceneEvent) -> Bool", { $0 == $1 } as @MainActor @Sendable (NFCWindowSceneEvent, NFCWindowSceneEvent) -> Bool, зависимости: ["UIKit"], главныйАктор: true)
        добавить("CoreNFC.NFCWindowSceneEvent.description(NFCWindowSceneEvent)", "String", "{ $0.description } as @MainActor @Sendable (NFCWindowSceneEvent) -> String", { $0.description } as @MainActor @Sendable (NFCWindowSceneEvent) -> String, зависимости: ["UIKit"], главныйАктор: true)
        добавить("CoreNFC.NFCWindowSceneEvent.hashValue(NFCWindowSceneEvent)", "Int", "{ $0.hashValue } as @MainActor @Sendable (NFCWindowSceneEvent) -> Int", { $0.hashValue } as @MainActor @Sendable (NFCWindowSceneEvent) -> Int, зависимости: ["UIKit"], главныйАктор: true)
        добавить("CoreNFC.NFCWindowSceneEvent.presentation()", "NFCWindowSceneEvent", "{ NFCWindowSceneEvent.presentation } as @MainActor @Sendable () -> NFCWindowSceneEvent", { NFCWindowSceneEvent.presentation } as @MainActor @Sendable () -> NFCWindowSceneEvent, зависимости: ["UIKit"], главныйАктор: true)
        добавить("CoreNFC.NFCWindowSceneEvent.readerDetected()", "NFCWindowSceneEvent", "{ NFCWindowSceneEvent.readerDetected } as @MainActor @Sendable () -> NFCWindowSceneEvent", { NFCWindowSceneEvent.readerDetected } as @MainActor @Sendable () -> NFCWindowSceneEvent, зависимости: ["UIKit"], главныйАктор: true)
    }
}
