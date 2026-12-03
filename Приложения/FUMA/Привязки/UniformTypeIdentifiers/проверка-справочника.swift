import Foundation
import UniformTypeIdentifiers

// Независимый оракул для обращений к системному справочнику в процессе simctl spawn.
struct ЗапросСправочника: Decodable {
    let id: String
    let аргументы: [String: String]
}

var типы: [String: String] = [:]
while let строка = readLine() {
    let запрос = try JSONDecoder().decode(ЗапросСправочника.self, from: Data(строка.utf8))
    guard let расширение = запрос.аргументы["расширение"] else { throw CocoaError(.coderValueNotFound) }
    типы[запрос.id] = UTType(filenameExtension: расширение)?.preferredMIMEType ?? ""
}
print(String(decoding: try JSONEncoder().encode(типы), as: UTF8.self))
