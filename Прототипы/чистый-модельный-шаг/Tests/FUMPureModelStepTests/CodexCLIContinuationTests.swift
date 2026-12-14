import CryptoKit
import Foundation
import Testing

@testable import FUMPureModelStep

private let trace = """
  {"type":"thread.started","thread_id":"synthetic-thread"}
  {"type":"turn.started"}
  {"type":"item.completed","item":{"id":"item_0","type":"agent_message","text":"{\\"suffix\\":\\"  ё🙂\\\\n\\"}"}}
  {"type":"turn.completed","usage":{"input_tokens":10,"cached_input_tokens":0,"cache_write_input_tokens":0,"output_tokens":5,"reasoning_output_tokens":0}}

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
    trace.replacingOccurrences(of: ",\"thread_id\":\"synthetic-thread\"", with: ""),
    trace.replacingOccurrences(of: "\"input_tokens\":10", with: "\"input_tokens\":true"),
    trace.replacingOccurrences(of: "\"input_tokens\":10", with: "\"input_tokens\":-1"),
    trace.replacingOccurrences(of: "\"type\":\"turn.started\"", with: "\"type\":\"turn.started\",\"tools\":[]"),
    trace.replacingOccurrences(of: "\"id\":\"item_0\",", with: ""),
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
  let catalog = Data("synthetic catalog".utf8)
  let digest = SHA256.hash(data: catalog).map { String(format: "%02x", $0) }.joined()
  let caller = CodexCLIContinuation(executable: URL(fileURLWithPath: "/does-not-exist"), catalog: catalog,
                                     expectedCatalogSHA256: digest, transport: transport)
  let suffix = try await caller.complete(prefix)
  #expect(suffix == "  ё🙂\n")
  await #expect(throws: CodexCLIContinuation.Failure.outputLimitExceeded) {
    try await caller.complete(prefix, maxSuffixBytes: 2)
  }
}

private let bundledTrace = trace.replacingOccurrences(
  of: #""type":"agent_message""#, with: #""type":"agent_message","phase":"final_answer""#
)

@Test func codexContinuationRequiresBundledFinalAnswerPhase() throws {
  #expect(try CodexCLIContinuation.parse(Data(bundledTrace.utf8), version: .v0177) == "  ё🙂\n")
  for invalid in [trace, bundledTrace.replacingOccurrences(of: "final_answer", with: "commentary")] {
    #expect(throws: CodexCLIContinuation.Failure.invalidEventStream) {
      try CodexCLIContinuation.parse(Data(invalid.utf8), version: .v0177)
    }
  }
}

@Test func codexContinuationPinsBundledCLIVersion() async throws {
  let catalog = Data("synthetic catalog".utf8)
  let digest = SHA256.hash(data: catalog).map { String(format: "%02x", $0) }.joined()
  let executable = URL(fileURLWithPath: "/does-not-exist")
  let actual = PrefixInspectingTransport(expected: "x", version: .v0177)
  let matching = CodexCLIContinuation(executable: executable, catalog: catalog, version: .v0177,
                                      expectedCatalogSHA256: digest, transport: actual)
  #expect(matching.provider.runtime == "codex-cli/0.177.1")
  #expect(try await matching.complete("x") == "  ё🙂\n")
  let mismatched = CodexCLIContinuation(executable: executable, catalog: catalog,
                                        expectedCatalogSHA256: digest, transport: actual)
  await #expect(throws: CodexCLIContinuation.Failure.unsupportedVersion) {
    try await mismatched.complete("x")
  }
}

private struct PrefixInspectingTransport: ModelOnlyProcessTransport {
  let expected: String
  var version: CodexCLIContinuation.Version = .v0174

  func run(_ specification: ModelOnlyProcessSpecification) async -> ModelOnlyProcessOutcome {
    if specification.arguments == ["--version"] { return .completed(Data("codex-cli \(version.rawValue)\n".utf8)) }
    guard !specification.arguments.contains(expected),
      specification.arguments.contains("gpt-6.2-sol"),
      specification.arguments.contains("include_environment_context=false"),
      zip(specification.arguments, specification.arguments.dropFirst()).contains(where: { $0 == "-c" && $1 == "project_doc_max_bytes=0" }),
      zip(specification.arguments, specification.arguments.dropFirst()).contains(where: { $0 == "--disable" && $1 == "goals" }),
      zip(specification.arguments, specification.arguments.dropFirst()).contains(where: { $0 == "--disable" && $1 == "image_generation" }),

      specification.arguments.contains(where: { $0.hasPrefix("model_catalog_json=") }),
      specification.environment["OPENAI_API_KEY"] == nil,
      let path = specification.standardInputURL,
      let prompt = try? String(contentsOf: path, encoding: .utf8),
      let line = prompt.split(separator: "\n").last,
      let input = try? JSONDecoder().decode([String: String].self, from: Data(line.utf8)),
      let prefix = input["prefix"], Data(prefix.utf8) == Data(expected.utf8)
    else { return .failed }
    return .completed(Data((version == .v0177 ? bundledTrace : trace).utf8))
  }
}

@Test func codexContinuationRejectsUnverifiedCatalog() async {
  let caller = CodexCLIContinuation(executable: URL(fileURLWithPath: "/does-not-exist"),
                                    catalog: Data("unverified".utf8), transport: PrefixInspectingTransport(expected: "x"))
  await #expect(throws: CodexCLIContinuation.Failure.unverifiedCatalog) {
    try await caller.complete("x")
  }
}

@Test func codexContinuationChecksGlobalInstructionMetadata() throws {
  let files = FileManager.default
  let home = files.temporaryDirectory.appendingPathComponent(UUID().uuidString)
  try files.createDirectory(at: home, withIntermediateDirectories: false)
  defer { try? files.removeItem(at: home) }

  try CodexCLIContinuation.verifyGlobalInstructions(at: home)
  let standard = home.appendingPathComponent("AGENTS.md")
  try Data().write(to: standard)
  try CodexCLIContinuation.verifyGlobalInstructions(at: home)

  for name in ["AGENTS.override.md", "AGENTS.md"] {
    let path = home.appendingPathComponent(name)
    try Data("synthetic instructions".utf8).write(to: path)
    #expect(throws: CodexCLIContinuation.Failure.unverifiedGlobalInstructions) {
      try CodexCLIContinuation.verifyGlobalInstructions(at: home)
    }
    try files.removeItem(at: path)
  }
  try files.createSymbolicLink(at: standard, withDestinationURL: home.appendingPathComponent("missing"))
  #expect(throws: CodexCLIContinuation.Failure.unverifiedGlobalInstructions) {
    try CodexCLIContinuation.verifyGlobalInstructions(at: home)
  }
}

private let framedRequest = #"""
  {"schema_version":1,"invocation_id":"codex-contract-probe",
   "provider":{"kind":"codex-cli","id":"fum.codex-cli.model-only.v1","model":"gpt-6.2-sol","runtime":"codex-cli/0.174.0"},
   "messages":[{"role":"system","content":"один ответ"},{"role":"user","content":"ёж"}],
   "response_format":"text","limits":{"max_output_bytes":64,"timeout_milliseconds":1000},
   "capabilities":{"tools":false,"files":false,"network":false}}
  """#

private struct ContractInspectingTransport: ModelOnlyProcessTransport {
  let version: String

  func run(_ specification: ModelOnlyProcessSpecification) async -> ModelOnlyProcessOutcome {
    if specification.arguments == ["--version"] { return .completed(Data(version.utf8)) }
    guard let path = specification.standardInputURL,
      let prompt = try? String(contentsOf: path, encoding: .utf8),
      let line = prompt.split(separator: "\n").last,
      let messages = try? JSONDecoder().decode([ModelMessage].self, from: Data(line.utf8)),
      messages.map(\.role) == [.system, .user],
      messages.map(\.content) == ["один ответ", "ёж"],
      (1...1000).contains(specification.timeoutMilliseconds)
    else { return .failed }
    return .completed(Data(trace.utf8))
  }
}

@Test func codexContinuationBindsResponseToStrictRequest() async throws {
  let request = try ModelStepJSON.decodeRequest(Data(framedRequest.utf8))
  let catalog = Data("synthetic catalog".utf8)
  let digest = SHA256.hash(data: catalog).map { String(format: "%02x", $0) }.joined()
  let caller = CodexCLIContinuation(
    executable: URL(fileURLWithPath: "/does-not-exist"), catalog: catalog, expectedCatalogSHA256: digest,
    transport: ContractInspectingTransport(version: "codex-cli 0.174.0\n"))
  let response = try await caller.complete(request)
  #expect(response.invocationID == "codex-contract-probe")
  #expect(response.inputSHA256 == (try ModelStepJSON.inputSHA256(for: request)))
  #expect(response.provider == CodexCLIContinuation.descriptor)
  #expect(Data(response.output.content.utf8) == Data("  ё🙂\n".utf8))
  #expect(response.metrics == ModelStepMetrics(inputBytes: 23, outputBytes: 9))
}

@Test func codexContinuationRejectsVersionBeforeGeneration() async throws {
  let request = try ModelStepJSON.decodeRequest(Data(framedRequest.utf8))
  let catalog = Data("synthetic catalog".utf8)
  let digest = SHA256.hash(data: catalog).map { String(format: "%02x", $0) }.joined()
  let caller = CodexCLIContinuation(
    executable: URL(fileURLWithPath: "/does-not-exist"), catalog: catalog, expectedCatalogSHA256: digest,
    transport: ContractInspectingTransport(version: "codex-cli 0.175.0\n"))
  let refusal = await #expect(throws: ModelStepContractError.self) { try await caller.complete(request) }
  #expect(refusal?.code == "provider_mismatch")
}

@Test func codexBuildAndRuntimeUseTheSameVersionBytes() throws {
  for version in CodexCLIContinuation.Version.allCases {
    let line = Data("codex-cli \(version.rawValue)\n".utf8)
    #expect(try CodexCLIContinuation.Version.detect(line) == version)
    for invalid in [line + line, Data(line.dropLast()), line + Data([0]), Data("codex-cli 99.0.0\n".utf8)] {
      #expect(throws: CodexCLIContinuation.Failure.unsupportedVersion) {
        try CodexCLIContinuation.Version.detect(invalid)
      }
    }
  }
}
