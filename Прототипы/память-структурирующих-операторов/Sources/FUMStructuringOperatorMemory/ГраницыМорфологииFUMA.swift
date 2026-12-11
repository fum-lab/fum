import Foundation

/// Вызывает закреплённый морфологический профиль для отдельных абзацев доски.
public struct ГраницыМорфологииFUMA: Sendable {
    private let программа: ОпределениеОператора

    public init(программа: ОпределениеОператора) {
        self.программа = программа
    }

    public func запрещённыеГраницы(_ графемы: [String]) throws -> [Int] {
        let разделы = графемы.indices.split { графемы[$0].first?.isNewline == true }
        return try разделы.flatMap { абзац -> [Int] in
            guard let начало = абзац.first, абзац.count <= 64 else { return [] }
            let текст = графемы[начало..<(начало + абзац.count)].joined()
            guard текст.count == абзац.count, текст.unicodeScalars.contains(where: {
                (0x0410...0x044F).contains($0.value) || $0.value == 0x0401 || $0.value == 0x0451
            }) else { return [] }
            let ответ = try ВводТекстаFUMA.выполнить(программа, ["текст": текст])
            let запреты = try JSONDecoder().decode([Bool].self, from: ответ)
            guard запреты.count == абзац.count + 1, запреты.first == false, запреты.last == false
            else { throw ОшибкаИсполнения("морфология-границы-доски", "Неверная маска запрещённых границ") }
            return запреты.indices.filter { запреты[$0] }.map { начало + $0 }
        }
    }
}
