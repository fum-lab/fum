import Foundation

package struct ИсполнительКарточек: Codable, Equatable {
    package let имя: String
    package let ветка: String

    package init(имя: String, ветка: String) {
        self.имя = имя
        self.ветка = ветка
    }

    func проверить() throws {
        let части = ветка.split(separator: "/", omittingEmptySubsequences: false)
        let допустимыеЧасти = части.allSatisfy {
            !$0.isEmpty && !$0.hasPrefix(".") && !$0.hasSuffix(".") && !$0.hasSuffix(".lock")
                && !$0.contains("..") && $0.utf8.allSatisfy {
                    (45...46).contains($0) || (48...57).contains($0) || (65...90).contains($0)
                        || (97...122).contains($0) || $0 == 95
                }
        }
        guard !имя.isEmpty, имя.utf8.count <= 100,
              имя.range(of: #"^[A-Za-z0-9][A-Za-z0-9._-]*$"#, options: .regularExpression) != nil,
              ветка.hasPrefix("refs/heads/"), ветка.utf8.count <= 240, допустимыеЧасти,
              части.dropFirst(2).dropLast().contains("codex")
        else { throw Отказ.невернаяКоманда }
    }
}

package struct НазначениеКарточки: Codable, Equatable {
    package let исполнитель: ИсполнительКарточек
    package let поколение: UInt64
    package var сдача: String?
}

package enum ДействиеНазначения: Codable {
    case начать(UUID)
    case завершить(UUID, String)
    case эффектаНеБыло(UUID, String)
    case сдать(String)
}
