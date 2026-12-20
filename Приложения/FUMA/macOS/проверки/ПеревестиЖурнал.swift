import CryptoKit
import Foundation
import FUMStructuringOperatorMemory

@main
struct ПеревестиЖурнал {
    static func main() throws {
        print("// ПеревестиЖурнал.swift — воспроизводимый перевод обеих версий журнала.")
        print("import FUMStructuringOperatorMemory")
        for (номер, имя) in ["исходныйЖурнал", "исправленныйЖурнал"].enumerated() {
            let путь = URL(fileURLWithPath: CommandLine.arguments[номер + 1])
            let данные = try Data(contentsOf: путь)
            if номер == 1 {
                print("\nlet итогСтендаSHA256 = \"\(Data(SHA256.hash(data: данные)).base64EncodedString())\"")
            }
            let граф = try ОпределениеОператора.разобрать(данные)
            let объект = try JSONSerialization.jsonObject(with: данные)
            let байты = try JSONSerialization.data(withJSONObject: объект, options: .sortedKeys)
            print("\nlet \(имя)SHA256 = \"\(Data(SHA256.hash(data: байты)).base64EncodedString())\"")
            let текст = try ПереводГрафаВSwift.исходник(граф)
            guard let начало = текст.range(of: "func выполнитьГраф(") else {
                throw CocoaError(.fileReadCorruptFile)
            }
            print("\nfunc \(имя)(\n" + текст[начало.upperBound...].trimmingCharacters(in: .newlines))
        }
    }
}
