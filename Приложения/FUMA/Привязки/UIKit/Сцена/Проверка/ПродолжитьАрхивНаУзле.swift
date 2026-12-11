import Foundation
import FUMStructuringOperatorMemory

@main
enum ПродолжитьАрхивНаУзле {
    static func main() {
        do {
            try продолжить()
        } catch {
            FileHandle.standardError.write(Data("Обмен архивом: \(error)\n".utf8))
            exit(2)
        }
    }

    private static func продолжить() throws {
        let аргументы = CommandLine.arguments
        guard аргументы.count == 2, аргументы[1].hasPrefix("/")
        else { throw АрхивВычисленияFUMA.Отказ.несовпадение }
        let каталог = URL(filePath: аргументы[1], directoryHint: .isDirectory)
        let отчёт = try АрхивВычисленияFUMA.продолжитьОбмен(каталог)
        try FileHandle.standardOutput.write(contentsOf: каноническиеДанные(отчёт))
    }
}
