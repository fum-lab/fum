// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import System
import XPC

extension КаталогAPI {
    mutating func бa2c4f56de80344d41da15c44() {
        часть0()
    }

    private mutating func часть0() {
        добавить("XPC.XPCArray.subscript(XPCArray,Int)->System.FileDescriptor?", "System.FileDescriptor?", "{ $0[$1] } as @MainActor @Sendable (XPCArray, Int) -> System.FileDescriptor?", { $0[$1] } as @MainActor @Sendable (XPCArray, Int) -> System.FileDescriptor?, зависимости: ["System"], главныйАктор: true)
        добавить("XPC.XPCDictionary.subscript(XPCDictionary,String)->System.FileDescriptor?", "System.FileDescriptor?", "{ $0[$1] } as @MainActor @Sendable (XPCDictionary, String) -> System.FileDescriptor?", { $0[$1] } as @MainActor @Sendable (XPCDictionary, String) -> System.FileDescriptor?, зависимости: ["System"], главныйАктор: true)
    }
}
