import Foundation
import FUMStructuringOperatorMemory

@main
struct ПеревестиЖурнал {
    static func main() throws {
        print("// ПеревестиЖурнал.swift — воспроизводимый перевод обеих версий журнала.")
        print("import FUMStructuringOperatorMemory")
        for (номер, имя) in ["исходныйЖурнал", "исправленныйЖурнал"].enumerated() {
            let путь = URL(fileURLWithPath: CommandLine.arguments[номер + 1])
            let граф = try ОпределениеОператора.разобрать(Data(contentsOf: путь))
            let текст = try ПереводГрафаВSwift.исходник(граф)
            guard let начало = текст.range(of: "func выполнитьГраф(") else {
                throw CocoaError(.fileReadCorruptFile)
            }
            print("\nfunc \(имя)(\n" + текст[начало.upperBound...].trimmingCharacters(in: .newlines))
        }
    }
}
