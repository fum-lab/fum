import Foundation
#if canImport(UniformTypeIdentifiers)
import UniformTypeIdentifiers
#endif

enum ОтказТипаСодержимого: String, Error {
    case тип = "тип-неизвестен"
    case платформа = "операция-недоступна"
}

func определитьТипСодержимого(_ аргументы: [String: String]) throws -> String {
    guard аргументы.count == 1, let расширение = аргументы["расширение"],
          !расширение.isEmpty, расширение.utf8.count <= 255,
          !расширение.hasPrefix("."), !расширение.contains("/"),
          расширение.rangeOfCharacter(from: .whitespacesAndNewlines.union(.controlCharacters)) == nil
    else { throw ПамятьAPI.Отказ.аргументы }
    #if canImport(UniformTypeIdentifiers)
    guard let тип = UTType(filenameExtension: расширение)?.preferredMIMEType else {
        throw ОтказТипаСодержимого.тип
    }
    return тип
    #else
    throw ОтказТипаСодержимого.платформа
    #endif
}
