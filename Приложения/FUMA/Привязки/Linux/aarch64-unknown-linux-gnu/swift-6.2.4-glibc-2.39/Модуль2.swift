// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Glibc

extension КаталогAPI {
    mutating func кандидатыLinux2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Foundation.POSIXErrorCode.!=(Glibc.POSIXErrorCode,Glibc.POSIXErrorCode)", "Bool", "{ $0 != $1 } as @Sendable (Glibc.POSIXErrorCode, Glibc.POSIXErrorCode) -> Bool", { $0 != $1 } as @Sendable (Glibc.POSIXErrorCode, Glibc.POSIXErrorCode) -> Bool, зависимости: ["Glibc"])
        добавить("Foundation.POSIXErrorCode.hashValue(Glibc.POSIXErrorCode)", "Int", "{ $0.hashValue } as @Sendable (Glibc.POSIXErrorCode) -> Int", { $0.hashValue } as @Sendable (Glibc.POSIXErrorCode) -> Int, зависимости: ["Glibc"])
    }
}
