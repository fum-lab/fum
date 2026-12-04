import Foundation

func областьВременныхОбъектов<T>(_ тело: () throws -> T) rethrows -> T {
    #if canImport(ObjectiveC)
    return try autoreleasepool(invoking: тело)
    #else
    return try тело()
    #endif
}
