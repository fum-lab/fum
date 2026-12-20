import Foundation
import Testing
@testable import FUMStructuringOperatorMemory

@Test func границаПродолженияFUMA() throws {
  let корень = (0..<5).reduce(URL(fileURLWithPath: #filePath)) { путь, _ in путь.deletingLastPathComponent() }
  let файл = корень.appendingPathComponent("fuma/packages/обратная-связь/граница-продолжения.json")
  let программа = try ОпределениеОператора.разобрать(Data(contentsOf: файл))
  struct Ответ: Decodable {
    let decision: String
    let effect_allowed: Bool
    let can_continue: Bool
  }
  func проверить(_ решение: String, память: Bool = true, писатель: String = "fresh-bound",
                доступ: String = "write-effect", зависимость: String = "independent",
                принято: String = "pending", корневая: Bool? = false, модель: Bool? = false,
                продолжение: Bool = false, эффект: Bool = false) throws {
    let вход = """
      {"case_id":"test","restore":{"memory_ready":\(память)},
       "scope":{"read_only_work_eligible":true,"write_scope_eligible":true},
       "live_binding":{"writer":"\(писатель)"},
       "next_action":{"access":"\(доступ)","dependency":"\(зависимость)","requires_root_acceptance":\(корневая.map(String.init) ?? "null")},
       "peer_result":{"acceptance":"\(принято)"},
       "model":{"selected":"test","runtime_observed":null,"runtime_state":"unknown","required_for_action":\(модель.map(String.init) ?? "null")}}
      """
    let результат = try AutomationExecutor.выполнить(программа, вход: .текст(вход)).результат
    guard case .текст(let json) = результат else { Issue.record("Ожидался JSON"); return }
    let ответ = try JSONDecoder().decode(Ответ.self, from: Data(json.utf8))
    #expect(ответ.decision == решение)
    #expect(ответ.effect_allowed == эффект)
    #expect(ответ.can_continue == продолжение)
  }
  try проверить("memory-recovery-not-ready", память: false)
  try проверить("memory-recovery-not-ready", память: false, доступ: "read-only")
  try проверить("continue-independent-effect", продолжение: true, эффект: true)
  try проверить("observe-live-writer-binding", писатель: "unknown")
  try проверить("continue-independent-read-only", писатель: "unknown", доступ: "read-only", продолжение: true)
  try проверить("await-root-acceptance", корневая: true)
  try проверить("await-root-acceptance", корневая: nil)
  try проверить("await-required-model-runtime", модель: nil)
  try проверить("await-required-model-runtime", модель: true)
  try проверить("classify-dependency", зависимость: "unknown")
  try проверить("await-direct-parent-acceptance", зависимость: "peer-output")
  try проверить("continue-after-direct-parent-acceptance-effect", зависимость: "peer-output",
                принято: "accepted", продолжение: true, эффект: true)
}
