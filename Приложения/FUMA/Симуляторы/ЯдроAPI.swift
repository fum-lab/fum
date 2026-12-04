// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import Glibc

extension КаталогAPI {
    mutating func `подключитьLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("Glibc.getegid()", "Int", "{ Int(Glibc.getegid()) } as @Sendable () -> Int", { Int(Glibc.getegid()) } as @Sendable () -> Int)
        добавить("Glibc.geteuid()", "Int", "{ Int(Glibc.geteuid()) } as @Sendable () -> Int", { Int(Glibc.geteuid()) } as @Sendable () -> Int)
        добавить("Glibc.getgid()", "Int", "{ Int(Glibc.getgid()) } as @Sendable () -> Int", { Int(Glibc.getgid()) } as @Sendable () -> Int)
        добавить("Glibc.getpagesize()", "Int32", "Glibc.getpagesize as @Sendable () -> Int32", Glibc.getpagesize as @Sendable () -> Int32)
        добавить("Glibc.getpid()", "Int", "{ Int(Glibc.getpid()) } as @Sendable () -> Int", { Int(Glibc.getpid()) } as @Sendable () -> Int)
        добавить("Glibc.getppid()", "Int", "{ Int(Glibc.getppid()) } as @Sendable () -> Int", { Int(Glibc.getppid()) } as @Sendable () -> Int)
        добавить("Glibc.getuid()", "Int", "{ Int(Glibc.getuid()) } as @Sendable () -> Int", { Int(Glibc.getuid()) } as @Sendable () -> Int)
    }
}
