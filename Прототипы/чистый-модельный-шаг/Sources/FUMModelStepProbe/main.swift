import Darwin
import FUMPureModelStep
import Foundation

private let fixture = """
  {
    "schema_version": 1,
    "invocation_id": "fixture-pure-model-step-v1",
    "provider": {
      "kind": "stub",
      "id": "fum.deterministic-echo.v1",
      "model": "deterministic-echo",
      "runtime": "FUMPureModelStep/1"
    },
    "messages": [
      {"role": "system", "content": "Верни только наблюдаемый текст."},
      {"role": "user", "content": "Предложение модели остаётся данными и не является действием."}
    ],
    "response_format": "text",
    "limits": {"max_output_bytes": 512, "timeout_milliseconds": 1000},
    "capabilities": {"tools": false, "files": false, "network": false}
  }
  """

private func printUsage() {
  print(
    """
    Использование: FUMModelStepProbe [fixture | stdin | (codex-profile | codex-prefix | codex-step) <путь-к-codex> <путь-к-каталогу> | --help]

    Без аргументов или с fixture выполняет встроенную детерминированную фикстуру.
    stdin читает один JSON-запрос версии 1 из стандартного ввода.
    codex-profile проверяет каталог и версию без вызова модели.
    codex-prefix читает префикс UTF-8 и записывает точные байты суффикса.
    codex-step читает один JSON-запрос версии 1 и выдаёт связанный с ним JSON-ответ.
    """
  )
}

private func write(_ data: Data, to handle: FileHandle) {
  handle.write(data)
  handle.write(Data("\n".utf8))
}

private func readBoundedStandardInput() -> Data {
  var input = Data()
  let readLimit = ModelStepJSON.maximumEnvelopeBytes + 1

  while input.count < readLimit {
    let chunk = FileHandle.standardInput.readData(
      ofLength: min(64 * 1_024, readLimit - input.count)
    )
    guard !chunk.isEmpty else { break }
    input.append(chunk)
  }
  return input
}

let arguments = Array(CommandLine.arguments.dropFirst())
let input: Data

switch arguments {
case _ where arguments.count == 3 && arguments[0] == "codex-profile" && arguments.dropFirst().allSatisfy({ $0.hasPrefix("/") }):
  do {
    let version = try await CodexCLIContinuation.buildProfile(
      executable: URL(fileURLWithPath: arguments[1]), catalog: Data(contentsOf: URL(fileURLWithPath: arguments[2])))
    print(version.rawValue)
    exit(0)
  } catch {
    write(Data("Проверка профиля Codex CLI не пройдена (\(error)).".utf8), to: .standardError)
    exit(2)
  }
case [], ["fixture"]:
  input = Data(fixture.utf8)
case ["stdin"]:
  input = readBoundedStandardInput()
case _ where arguments.count == 3 && arguments[0] == "codex-step" && arguments.dropFirst().allSatisfy({ $0.hasPrefix("/") }):
  var invocationID: String?
  do {
    let request = try ModelStepJSON.decodeRequest(readBoundedStandardInput())
    invocationID = request.invocationID
    let catalog = try Data(contentsOf: URL(fileURLWithPath: arguments[2]))
    guard let version = CodexCLIContinuation.Version(runtime: request.provider.runtime) else {
      throw ModelStepContractError(code: "provider_mismatch", message: "Требуется закреплённый профиль Codex CLI.")
    }
    let caller = CodexCLIContinuation(executable: URL(fileURLWithPath: arguments[1]), catalog: catalog,
                                      version: version)
    let response = try await caller.complete(request)
    write(try ModelStepJSON.encodeResponse(response), to: .standardOutput)
    exit(0)
  } catch {
    let safeError = error as? ModelStepContractError ?? ModelStepContractError(
      code: "provider_unavailable", message: "Не удалось открыть профиль Codex CLI.")
    let envelope = ModelStepErrorEnvelope(invocationID: invocationID, error: safeError)
    if let data = try? ModelStepJSON.encodeError(envelope) { write(data, to: .standardError) }
    exit(2)
  }
case _ where arguments.count == 3 && arguments[0] == "codex-prefix" && arguments.dropFirst().allSatisfy({ $0.hasPrefix("/") }):
  do {
    guard let prefix = String(data: readBoundedStandardInput(), encoding: .utf8) else {
      throw CodexCLIContinuation.Failure.invalidLimits
    }
    let catalog = try Data(contentsOf: URL(fileURLWithPath: arguments[2]))
    let caller = CodexCLIContinuation(executable: URL(fileURLWithPath: arguments[1]), catalog: catalog)
    let suffix = try await caller.complete(prefix)
    FileHandle.standardOutput.write(Data(suffix.utf8))
    exit(0)
  } catch {
    fputs("Codex CLI: не удалось получить проверенный суффикс.\n", stderr)
    exit(2)
  }
case ["--help"], ["-h"]:
  printUsage()
  exit(0)
default:
  fputs("Неизвестная команда. Используйте --help.\n", stderr)
  exit(2)
}

var invocationID: String?
do {
  let request = try ModelStepJSON.decodeRequest(input)
  invocationID = request.invocationID
  let response = try DeterministicEchoProvider().complete(request)
  write(try ModelStepJSON.encodeResponse(response), to: .standardOutput)
} catch let error as ModelStepContractError {
  let envelope = ModelStepErrorEnvelope(invocationID: invocationID, error: error)
  if let data = try? ModelStepJSON.encodeError(envelope) {
    write(data, to: .standardError)
  }
  exit(2)
} catch {
  let safeError = ModelStepContractError(
    code: "internal_error",
    message: "Непредвиденная ошибка модельного шага.",
    retryable: false
  )
  let envelope = ModelStepErrorEnvelope(invocationID: invocationID, error: safeError)
  if let data = try? ModelStepJSON.encodeError(envelope) {
    write(data, to: .standardError)
  }
  exit(2)
}
