// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import libexslt

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б1e07977b895e716dc3ee5034_0() {
        часть0()
    }

    private mutating func часть0() {
        добавить("libexslt.LIBEXSLT_DOTTED_VERSION() get", "String", "{ libexslt.LIBEXSLT_DOTTED_VERSION } as @Sendable () -> String", { libexslt.LIBEXSLT_DOTTED_VERSION } as @Sendable () -> String)
        добавить("libexslt.LIBEXSLT_VERSION() get", "Int32", "{ libexslt.LIBEXSLT_VERSION } as @Sendable () -> Int32", { libexslt.LIBEXSLT_VERSION } as @Sendable () -> Int32)
        добавить("libexslt.LIBEXSLT_VERSION_EXTRA() get", "String", "{ libexslt.LIBEXSLT_VERSION_EXTRA } as @Sendable () -> String", { libexslt.LIBEXSLT_VERSION_EXTRA } as @Sendable () -> String)
        добавить("libexslt.LIBEXSLT_VERSION_STRING() get", "String", "{ libexslt.LIBEXSLT_VERSION_STRING } as @Sendable () -> String", { libexslt.LIBEXSLT_VERSION_STRING } as @Sendable () -> String)
        добавить("libexslt.exsltCommonRegister()", "Void", "libexslt.exsltCommonRegister as @Sendable () -> Void", libexslt.exsltCommonRegister as @Sendable () -> Void)
        добавить("libexslt.exsltDateRegister()", "Void", "libexslt.exsltDateRegister as @Sendable () -> Void", libexslt.exsltDateRegister as @Sendable () -> Void)
        добавить("libexslt.exsltDynRegister()", "Void", "libexslt.exsltDynRegister as @Sendable () -> Void", libexslt.exsltDynRegister as @Sendable () -> Void)
        добавить("libexslt.exsltFuncRegister()", "Void", "libexslt.exsltFuncRegister as @Sendable () -> Void", libexslt.exsltFuncRegister as @Sendable () -> Void)
        добавить("libexslt.exsltLibexsltVersion() get", "Int32", "{ libexslt.exsltLibexsltVersion } as @Sendable () -> Int32", { libexslt.exsltLibexsltVersion } as @Sendable () -> Int32)
        добавить("libexslt.exsltLibxmlVersion() get", "Int32", "{ libexslt.exsltLibxmlVersion } as @Sendable () -> Int32", { libexslt.exsltLibxmlVersion } as @Sendable () -> Int32)
        добавить("libexslt.exsltLibxsltVersion() get", "Int32", "{ libexslt.exsltLibxsltVersion } as @Sendable () -> Int32", { libexslt.exsltLibxsltVersion } as @Sendable () -> Int32)
        добавить("libexslt.exsltMathRegister()", "Void", "libexslt.exsltMathRegister as @Sendable () -> Void", libexslt.exsltMathRegister as @Sendable () -> Void)
        добавить("libexslt.exsltRegisterAll()", "Void", "libexslt.exsltRegisterAll as @Sendable () -> Void", libexslt.exsltRegisterAll as @Sendable () -> Void)
        добавить("libexslt.exsltSaxonRegister()", "Void", "libexslt.exsltSaxonRegister as @Sendable () -> Void", libexslt.exsltSaxonRegister as @Sendable () -> Void)
        добавить("libexslt.exsltSetsRegister()", "Void", "libexslt.exsltSetsRegister as @Sendable () -> Void", libexslt.exsltSetsRegister as @Sendable () -> Void)
        добавить("libexslt.exsltStrRegister()", "Void", "libexslt.exsltStrRegister as @Sendable () -> Void", libexslt.exsltStrRegister as @Sendable () -> Void)
    }
}
#endif
