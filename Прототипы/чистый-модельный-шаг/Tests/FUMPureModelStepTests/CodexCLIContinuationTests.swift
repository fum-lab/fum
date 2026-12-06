import Foundation
import Testing

@testable import FUMPureModelStep

private let trace = """
  {"type":"thread.started"}
  {"type":"turn.started"}
  {"type":"item.completed","item":{"type":"agent_message","text":"{\\"suffix\\":\\"  ё🙂\\\\n\\"}"}}
  {"type":"turn.completed"}

  """

@Test func codexContinuationPreservesSuffixBytes() throws {
  let suffix = try CodexCLIContinuation.parse(Data(trace.utf8))
  #expect(Data(suffix.utf8) == Data("  ё🙂\n".utf8))
}

@Test func codexContinuationRejectsUnexpectedEventsAndIncompleteOutput() {
  let invalid = [
    trace.replacingOccurrences(of: "agent_message", with: "command_execution"),
    trace.replacingOccurrences(of: "turn.completed", with: "turn.failed"),
    trace.replacingOccurrences(of: "turn.started", with: "thread.started"),
    String(trace.dropLast()),
    trace + trace,
  ]
  for value in invalid {
    #expect(throws: CodexCLIContinuation.Failure.invalidEventStream) {
      try CodexCLIContinuation.parse(Data(value.utf8))
    }
  }
}

@Test func codexContinuationReceivesPrefixOnStandardInput() async throws {
  let prefix = "  ё🙂\n  ё🙂\n"
  let transport = PrefixInspectingTransport(expected: prefix)
  let caller = CodexCLIContinuation(executable: URL(fileURLWithPath: "/does-not-exist"), transport: transport)
  let suffix = try await caller.complete(prefix)
  #expect(suffix == "  ё🙂\n")
  await #expect(throws: CodexCLIContinuation.Failure.outputLimitExceeded) {
    try await caller.complete(prefix, maxSuffixBytes: 2)
  }
}

private struct PrefixInspectingTransport: ModelOnlyProcessTransport {
  let expected: String

  func run(_ specification: ModelOnlyProcessSpecification) async -> ModelOnlyProcessOutcome {
    guard !specification.arguments.contains(expected),
      specification.environment["OPENAI_API_KEY"] == nil,
      let path = specification.standardInputURL,
      let prompt = try? String(contentsOf: path, encoding: .utf8),
      let line = prompt.split(separator: "\n").last,
      let input = try? JSONDecoder().decode([String: String].self, from: Data(line.utf8)),
      let prefix = input["prefix"], Data(prefix.utf8) == Data(expected.utf8)
    else { return .failed }
    return .completed(Data(trace.utf8))
  }
}
