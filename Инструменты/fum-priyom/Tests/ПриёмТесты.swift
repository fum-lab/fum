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
