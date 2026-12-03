// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Darwin
import Foundation
import IOKit

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б11d7bf5aca31e1927f3783e6_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("IOKit.IORPCMessageErrorReturnContent.init(hdr:IORPCMessage,result:Darwin.kern_return_t,pad:UInt32)", "IORPCMessageErrorReturnContent", "{ IORPCMessageErrorReturnContent(hdr: $0, result: $1, pad: $2) } as @Sendable (IORPCMessage, Darwin.kern_return_t, UInt32) -> IORPCMessageErrorReturnContent", { IORPCMessageErrorReturnContent(hdr: $0, result: $1, pad: $2) } as @Sendable (IORPCMessage, Darwin.kern_return_t, UInt32) -> IORPCMessageErrorReturnContent, зависимости: ["Darwin"])
        добавить("IOKit.IORPCMessageErrorReturnContent.result(IORPCMessageErrorReturnContent)", "Darwin.kern_return_t", "{ $0.result } as @Sendable (IORPCMessageErrorReturnContent) -> Darwin.kern_return_t", { $0.result } as @Sendable (IORPCMessageErrorReturnContent) -> Darwin.kern_return_t, зависимости: ["Darwin"])
        добавить("IOKit.IOServiceInterestContent64.messageArgument(IOServiceInterestContent64)", "Darwin.io_user_reference_t", "{ $0.messageArgument } as @Sendable (IOServiceInterestContent64) -> Darwin.io_user_reference_t", { $0.messageArgument } as @Sendable (IOServiceInterestContent64) -> Darwin.io_user_reference_t, зависимости: ["Darwin"])
    }
}
#endif
