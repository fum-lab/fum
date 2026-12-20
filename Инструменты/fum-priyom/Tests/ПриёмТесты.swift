import Foundation
import Testing
@testable import FUMIntake

@Test func равныйПриоритет() {
    let a = Обращение(number: 7, title: "[FUM-RELEASE] Ошибка", updated_at: "2026-12-01", pull_request: nil)
    let b = Обращение(number: 8, title: "[FUM-RELEASE] Функция", updated_at: "2026-12-01", pull_request: .init())
    let c = Обращение(number: 1, title: "Обсуждение [FUM-RELEASE]", updated_at: "2026-11-30", pull_request: nil)
    #expect(очередь([[b, c], [a, b]]).map(\.number) == [7, 8])
}

@Test func проверкаПредложения() {
    var p = Предложение(number: 8, state: "OPEN", baseRefName: "fum-lab/fum", baseRefOid: "A", headRefOid: "B", isDraft: false, mergeStateStatus: "CLEAN", reviewDecision: "APPROVED", statusCheckRollup: [.init(status: "COMPLETED", conclusion: "SUCCESS", state: nil)])
    #expect(p.этап("A", "B") == "MANUAL_DECISION")
    #expect(p.этап("A", "C") == "RECHECK")
    #expect(p.этап("D", "B") == "RECHECK")
    p.isDraft = true
    #expect(p.этап("A", "B") == "DRAFT")
    p.isDraft = false
    p.statusCheckRollup = []
    #expect(p.этап("A", "B") == "CHECKS")
    p.baseRefName = "fum-lab/fum/master"
    #expect(p.этап("A", "B") == "WRONG_BASE")
    p.baseRefName = "fum-lab/fuma"
    #expect(p.этап("A", "B") == "WRONG_BASE")
    p.baseRefName = "other"
    #expect(p.этап("A", "B") == "WRONG_BASE")
}

@Test func отказыПриёма() {
    var p = Предложение(number: 7, state: "OPEN", baseRefName: "fum-lab/fum", baseRefOid: "A", headRefOid: "B", isDraft: false, mergeStateStatus: "DIRTY", reviewDecision: "", statusCheckRollup: [.init(status: nil, conclusion: nil, state: "FAILURE")])
    #expect(p.этап("A", "B") == "CHECKS")
    p.statusCheckRollup = [.init(status: nil, conclusion: nil, state: "SUCCESS")]
    #expect(p.этап("A", "B") == "REVIEW")
    p.reviewDecision = "APPROVED"
    #expect(p.этап("A", "B") == "HOLD")
    p.state = "CLOSED"
    #expect(p.этап("A", "B") == "CLOSED")
}

@Test func версииКомментариев() {
    let a = Комментарий(id: 7807815327, updated_at: "2026-12-17T13:41:03Z")
    let b = Комментарий(id: a.id, updated_at: "2026-12-18T13:41:03Z")
    let c = Комментарий(id: 1, updated_at: a.updated_at)
    let итог = комментарии([[b, c], [a, b]])
    #expect(итог?.map(\.id) == [1, 7807815327])
    #expect(итог?.last?.updated_at == b.updated_at)
    #expect(комментарии([[]])?.isEmpty == true)
    #expect(комментарии([]) == nil)
    #expect(комментарии([[a, .init(id: 0, updated_at: a.updated_at)]]) == nil)
    #expect(комментарии([[.init(id: 1, updated_at: "ошибка")]]) == nil)
}

@Test func отчётWindows() {
    let sha = String(repeating: "a", count: 40)
    let платформа = "MINGW64_NT-10.0-26100"
    let строки = [
        "\(платформа) aarch64", "git version 2.56", "snapshot.pack: OK",
        "FUM route=executor source=\(sha) platform=\(платформа)",
        "FUM EXECUTOR unchanged=verified",
        "FUM CORE PASS source=\(sha) clones=2 generation=9 duplicate=rejected uuid=matched answer=matched replay=9 chain=verified",
        "FUM OFFICE PASS \(sha)", "FUM EXIT 0"
    ]
    func принят(_ вход: [String], _ версия: String) -> Bool {
        согласованОтчётWindows(вход.joined(separator: "\r\n") + "\r\n", версия)
    }
    #expect(принят(строки, sha))
    var повтор = строки
    повтор.insert(строки[0], at: 2)
    #expect(принят(повтор, sha))
    for другой in ["Linux aarch64", "Darwin arm64", "MSYS_NT-10.0 x86_64", "\(платформа) x86_64"] {
        повтор[2] = другой
        #expect(!принят(повтор, sha))
    }
    #expect(согласованОтчётWindows(строки.joined(separator: "\n"), sha))
    #expect(!принят(строки, String(repeating: "b", count: 40)))
    for i in [0, 3, 4, 5, 6, 7] {
        var копия = строки
        копия.remove(at: i)
        #expect(!принят(копия, sha))
        if i > 0 {
            копия = строки
            копия.insert(строки[i], at: i)
            #expect(!принят(копия, sha))
        }
    }
    for помеха in ["FUM FAIL stage=source", "OFFICE FAIL stage=swift exit=73",
                   "FUM DISK PASS writers=2 committed=1 generation=10 stale=rejected",
                   "FUM OFFICE VERIFIED \(sha)", "FUM CORE PASS source=bad", "FUM EXIT 1"] {
        var копия = строки
        копия.insert(помеха, at: 4)
        #expect(!принят(копия, sha))
    }
    for заголовок in ["Darwin arm64", "MSYS_OTHER x86_64", "Linux aarch64"] {
        var копия = строки
        копия[0] = заголовок
        #expect(!принят(копия, sha))
    }
    var перестановка = строки
    перестановка.swapAt(4, 5)
    #expect(!принят(перестановка, sha))
    #expect(!принят(строки + ["trailing"], sha))
}

@Test func привязкаОстановки() throws {
    let чат = "12345678-1234-1234-1234-123456789abc"
    let команда = "exec 'stop' '--идентификатор-обработчика' 'fum.stop-handler.1' '--codex-thread-id' '\(чат)' '--идентификатор-узла' 'lab/fum' '--ожидаемый-cwd' '/work dir'"
    func проверить(_ команды: [String], _ путь: String = "/work dir", _ ветка: String = "refs/heads/lab/fum") throws -> String {
        let список = команды.map { ["command": $0] }
        let данные = try JSONEncoder().encode(["hooks": ["Stop": [["hooks": список]]]])
        return try привязкаStop(данные, чат, путь, ветка)
    }
    #expect(try проверить([команда]) == "MATCH")
    #expect(try проверить([команда], "/other") == "CWD")
    #expect(try проверить([команда], "/work dir", "DETACHED") == "DETACHED")
    #expect(try проверить([команда.replacingOccurrences(of: "lab/fum", with: "lab/fum/master")]) == "NODE")
    #expect(try проверить([команда, команда]) == "AMBIGUOUS")
    #expect(try проверить([команда.replacingOccurrences(of: чат, with: "12345678-1234-1234-1234-123456789abd")]) == "UNBOUND")
    #expect(try проверить([команда + " '--ожидаемый-cwd' '/other'"]) == "INVALID")
}

@Test func отчётКлонаWindows() {
    let sha = String(repeating: "a", count: 40)
    let ветка = "example/fum"
    let строки = [
        "MINGW64_NT-10.0-26100 x86_64",
        "FUM FORK PASS \(ветка) \(sha)",
        "FUM route=executor source=\(sha) platform=MINGW64_NT-10.0-26100",
        "FUM EXECUTOR unchanged=verified",
        "FUM CORE PASS source=\(sha) clones=2 generation=9 duplicate=rejected uuid=matched answer=matched replay=9 chain=verified",
        "FUM EXIT 0"
    ]
    func принят(_ вход: [String], _ имя: String = "example/fum") -> Bool {
        согласованОтчётWindows(вход.joined(separator: "\r\n"), sha, форк: имя)
    }
    #expect(принят(строки))
    #expect(!согласованОтчётWindows(строки.joined(separator: "\n"), sha))
    #expect(!принят(строки, "other/fum"))
    for i in строки.indices.dropFirst() {
        var копия = строки
        копия.remove(at: i)
        #expect(!принят(копия))
        копия = строки
        копия.insert(строки[i], at: i)
        #expect(!принят(копия))
    }
    var смесь = строки
    смесь.insert("FUM OFFICE PASS \(sha)", at: 5)
    #expect(!принят(смесь))
    for имя in ["fum-lab/fum", "x", "x/y/z", "x/y\n"] {
        смесь = строки
        смесь[1] = "FUM FORK PASS \(имя) \(sha)"
        #expect(!принят(смесь, имя))
    }
}
