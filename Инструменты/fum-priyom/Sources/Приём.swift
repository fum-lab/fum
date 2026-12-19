import Foundation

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
        guard baseRefName == "fum-lab/fum/master" else { return "WRONG_BASE" }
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
        let decoder = JSONDecoder()
        if args.isEmpty {
            let pages = try decoder.decode([[Обращение]].self, from: data)
            guard !pages.isEmpty else { exit(2) }
            let items = очередь(pages)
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
