import Foundation

func согласованОтчётWindows(_ текст: String, _ sha: String) -> Bool {
    guard sha.utf8.count == 40, sha.utf8.allSatisfy({ (48...57).contains($0) || (97...102).contains($0) }),
          !текст.utf8.contains(0) else { return false }
    let строки = текст.replacingOccurrences(of: "\r\n", with: "\n").split(separator: "\n")
    guard let первая = строки.first, строки.last == "FUM EXIT 0" else { return false }
    let поля = первая.split(separator: " ")
    guard поля.count == 2, поля[0].hasPrefix("MINGW") || поля[0].hasPrefix("MSYS"),
          ["aarch64", "arm64", "x86_64", "i686"].contains(String(поля[1])) else { return false }
    let ожидания = [
        "FUM route=executor source=\(sha) platform=\(поля[0])",
        "FUM EXECUTOR unchanged=verified",
        "FUM CORE PASS source=\(sha) clones=2 generation=9 duplicate=rejected uuid=matched answer=matched replay=9 chain=verified",
        "FUM OFFICE PASS \(sha)",
        "FUM EXIT 0"
    ]
    var шаг = 0
    for строка in строки {
        // Оболочка и проверка снимка независимо печатают uname -sm.
        let части = строка.split(separator: " ")
        if части.count == 2, части[0] == "Linux" || части[0] == "Darwin"
            || части[0].hasPrefix("MINGW") || части[0].hasPrefix("MSYS") {
            guard части == поля else { return false }
            continue
        }
        if строка.hasPrefix("FUM scratch=") { continue }
        guard строка.hasPrefix("FUM ") || строка.hasPrefix("OFFICE ") else { continue }
        guard шаг < ожидания.count, строка == ожидания[шаг] else { return false }
        шаг += 1
    }
    return шаг == ожидания.count
}


struct Обращение: Decodable {
    struct PR: Decodable {}
    let number: Int
    let title: String
    let updated_at: String
    let pull_request: PR?
}

func очередь(_ страницы: [[Обращение]]) -> [Обращение] {
    var версии = [Int: Обращение]()
    for запись in страницы.joined() {
        if let старая = версии[запись.number], старая.updated_at > запись.updated_at { continue }
        версии[запись.number] = запись
    }
    return версии.values.filter { $0.title.hasPrefix("[FUM-RELEASE] ") }.sorted { $0.number < $1.number }
}

struct Комментарий: Decodable {
    let id: UInt64
    let updated_at: String
}

func комментарии(_ страницы: [[Комментарий]]) -> [Комментарий]? {
    guard !страницы.isEmpty else { return nil }
    let формат = ISO8601DateFormatter()
    var последние = [UInt64: Комментарий]()
    for запись in страницы.joined() {
        guard запись.id > 0, let дата = формат.date(from: запись.updated_at),
              формат.string(from: дата) == запись.updated_at else { return nil }
        if let ранее = последние[запись.id], ранее.updated_at >= запись.updated_at { continue }
        последние[запись.id] = запись
    }
    return последние.values.sorted { $0.id < $1.id }
}

struct Предложение: Decodable {
    struct Проверка: Decodable {
        let status, conclusion, state: String?
        var успех: Bool {
            if let status { return status == "COMPLETED" && conclusion == "SUCCESS" }
            return state == "SUCCESS"
        }
    }
    let number: Int
    var state, baseRefName, baseRefOid, headRefOid: String
    var isDraft: Bool
    var mergeStateStatus, reviewDecision: String?
    var statusCheckRollup: [Проверка]

    func этап(_ база: String, _ версия: String) -> String {
        guard state == "OPEN" else { return "CLOSED" }
        guard baseRefName == "fum-lab/fum" else { return "WRONG_BASE" }
        guard baseRefOid == база && headRefOid == версия else { return "RECHECK" }
        guard !isDraft else { return "DRAFT" }
        guard !statusCheckRollup.isEmpty, statusCheckRollup.allSatisfy(\.успех) else { return "CHECKS" }
        guard reviewDecision == "APPROVED" else { return "REVIEW" }
        guard mergeStateStatus == "CLEAN" else { return "HOLD" }
        return "MANUAL_DECISION"
    }
}

@main
enum Приём {
    static func main() {
        do { try run() }
        catch {
            FileHandle.standardError.write(Data("FUM INVALID RESPONSE\n".utf8))
            exit(2)
        }
    }

    static func run() throws {
        let args = Array(CommandLine.arguments.dropFirst())
        let data = FileHandle.standardInput.readDataToEndOfFile()
        if args.first == "--windows-report" {
            guard args.count == 2, let текст = String(data: data, encoding: .utf8) else { exit(2) }
            guard согласованОтчётWindows(текст, args[1]) else { print("HOLD"); exit(1) }
            print("FUM WINDOWS REPORT CONSISTENT", args[1])
            return
        }
        let decoder = JSONDecoder()
        if args.count == 2, args[0] == "--comments" {
            guard let номер = Int(args[1]), номер > 0,
                  let записи = комментарии(try decoder.decode([[Комментарий]].self, from: data)) else { exit(2) }
            for запись in записи { print("COMMENT", номер, запись.id, запись.updated_at) }
            return
        }
        if args.isEmpty {
            let pages = try decoder.decode([[Обращение]].self, from: data)
            guard !pages.isEmpty else { exit(2) }
            let items = очередь(pages)
            guard items.allSatisfy({ $0.number > 0 && !$0.updated_at.contains(where: \.isWhitespace) }) else { exit(2) }
            for item in items {
                print("P0", item.pull_request == nil ? "ISSUE" : "PR", item.number, item.updated_at)
            }
            print("FUM P0", items.count)
            return
        }
        let pr = try decoder.decode(Предложение.self, from: data)
        guard (args.count == 1 || args.count == 3), Int(args[0]) == pr.number else { exit(2) }
        let result = pr.этап(args.count == 3 ? args[1] : pr.baseRefOid, args.count == 3 ? args[2] : pr.headRefOid)
        print("PR", pr.number, pr.baseRefOid, pr.headRefOid, result)
        if args.count == 3 && result != "MANUAL_DECISION" { exit(3) }
    }
}
