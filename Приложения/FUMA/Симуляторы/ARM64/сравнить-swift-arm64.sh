#!/bin/bash
set -euo pipefail

[[ $# == 4 && $1 == /* && -x $1 && $2 == /* && -x $2 && $3 == /* && $4 == /* ]]
probe=$1
vz=$2
output=$3
llvm=$4
source_dir=$(cd "$(dirname "$0")" && pwd -P)
graph="$source_dir/../../../../fuma/packages/три-исполнителя"
fixtures="$graph/входы.json"
out=$(mktemp -d "$output/swift-arm64.XXXXXX")
printf '%s\n' "$out"

"$probe" исполнить --определение "$graph/переводчик.json" --вход текст < "$graph/программа.json" |
    jq -ce '."результат"."значение" | fromjson' > "$out/release.json"
jq -ej '.swift | strings' "$out/release.json" > "$out/Вычисление.swift"
jq -ej '.arm64 | strings' "$out/release.json" > "$out/computation.s"
cmp "$graph/Вычисление.swift" "$out/Вычисление.swift"
cmp "$graph/Вычисление.s" "$out/computation.s"
jq -er '.[] | "    .quad " + (."вход" | map(tostring) | join(", "))' "$fixtures" > "$out/Inputs.S.inc"

cat > "$out/main.swift" <<'SWIFT'
import Dispatch
import Foundation

struct Case: Decodable {
    let inputs: [Int64]
    enum CodingKeys: String, CodingKey { case inputs = "вход" }
}
let cases = try JSONDecoder().decode([Case].self, from: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1])))
let rounds = Int(CommandLine.arguments[2])!
precondition(!cases.isEmpty && cases.allSatisfy { $0.inputs.count == 3 } && rounds > 0)
let inputs = cases.map { ($0.inputs[0], $0.inputs[1], $0.inputs[2]) }

var bytes = Data()
@MainActor func appendWord(_ value: Int64) {
    var word = value.littleEndian
    withUnsafeBytes(of: &word) { bytes.append(contentsOf: $0) }
}
for (a, b, c) in inputs {
    let value = вычислить(a, b, c)
    appendWord(value ?? 0)
    appendWord(value == nil ? 0 : 1)
}
var sum: Int64 = 0
var valid: Int64 = 0
let start = DispatchTime.now().uptimeNanoseconds
for _ in 0..<rounds {
    for (a, b, c) in inputs {
        if let result = вычислить(a, b, c) {
            sum &+= result
            valid &+= 1
        }
    }
}
let nanos = DispatchTime.now().uptimeNanoseconds - start
print("\(nanos) \(sum) \(valid) \(bytes.base64EncodedString())")
SWIFT

xcrun swiftc -swift-version 6 -O -warnings-as-errors "$out/Вычисление.swift" "$out/main.swift" -o "$out/swift-bench"
"$llvm/clang" --target=aarch64-none-elf -I "$graph/ARM64" -I "$source_dir" \
    -DFUMA_VZ -DFUMA_VZ_PCI -DFUMA_EXPECTED_PCI=0x1042 -DFUMA_VZ_BLOCK -DFUMA_VZ_WRITE \
    -DFUMA_A64_BENCHMARK -DFUMA_EXPECTED=11 "-DFUMA_GRAPH=\"$out/computation.s\"" \
    "-DFUMA_A64_BENCH_INPUTS=\"$out/Inputs.S.inc\"" -c "$source_dir/загрузка.S" -o "$out/bench.o"
relocations=$("$llvm/llvm-readelf" --relocations "$out/bench.o")
[[ "$relocations" == *"There are no relocations"* ]]
[[ -z $("$llvm/llvm-nm" --undefined-only "$out/bench.o") ]]
"$llvm/llvm-objcopy" -O binary --only-section=.text "$out/bench.o" "$out/bench.Image"

python3 -B - "$out" "$fixtures" "$vz" <<'PY'
import base64
import hashlib
import json
import math
import pathlib
import statistics
import struct
import subprocess
import sys
import time

out = pathlib.Path(sys.argv[1])
fixtures_path = pathlib.Path(sys.argv[2])
vz = sys.argv[3]
fixtures = json.loads(fixtures_path.read_bytes())
rounds = 100_000
repetitions = 21
expected = b"".join(struct.pack("<qQ", item["ответ"] or 0, item["ответ"] is not None) for item in fixtures)
expected_sum = rounds * sum(item["ответ"] or 0 for item in fixtures)
expected_valid = rounds * sum(item["ответ"] is not None for item in fixtures)
disk = out / "series.raw"
initial_disk = b"2" + bytes(4095)
samples = {"swift": [], "arm64": []}
errors = []


def swift():
    start = time.monotonic_ns()
    run = subprocess.run([out / "swift-bench", fixtures_path, str(rounds)],
                         check=True, capture_output=True, timeout=15)
    wall_ns = time.monotonic_ns() - start
    nanos, total, valid, encoded = run.stdout.split()
    assert base64.b64decode(encoded) == expected
    assert (int(total), int(valid)) == (expected_sum, expected_valid)
    return int(nanos), wall_ns


def arm64():
    disk.write_bytes(initial_disk)
    start = time.monotonic_ns()
    run = subprocess.run([vz, "--проверить-arm64", out / "bench.Image", disk, "--запись"],
                         capture_output=True, timeout=15)
    result = disk.read_bytes()
    wall_ns = time.monotonic_ns() - start
    ticks, hz, total, valid = struct.unpack_from("<QQqQ", result, 512)
    data_start = 512 + 32
    correct = (result[:512] == initial_disk[:512] and result[data_start:data_start+len(expected)] == expected
               and (total, valid) == (expected_sum, expected_valid) and hz > 0 and ticks > 0)
    if run.returncode or run.stdout != b"FUMA:VZ:PSCI:OFF\n":
        errors.append({"return_code": run.returncode, "result_correct": correct,
                       "stderr_first_line": run.stderr.decode(errors="replace").partition("\n")[0][:400]})
        return None
    assert correct
    return ticks * 1_000_000_000 / hz, wall_ns, hz


swift()
assert arm64() is not None, errors
with (out / "series.jsonl").open("x", buffering=1) as log:
    for attempt in range(repetitions + 5):
        order = [("swift", swift), ("arm64", arm64)]
        if attempt % 2:
            order.reverse()
        for name, run in order:
            if len(samples[name]) >= repetitions:
                continue
            result = run()
            if result is not None:
                samples[name].append(result)
            log.write(json.dumps({"executor": name, "attempt": attempt, "measurement_ns": result,
                                  "error": errors[-1] if result is None else None}) + "\n")
        if min(map(len, samples.values())) == repetitions:
            break
assert min(map(len, samples.values())) == repetitions, errors


def stats(numbers):
    values = sorted(numbers)
    return {"median_ms": statistics.median(values) / 1e6,
            "p95_ms": values[math.ceil(0.95 * len(values)) - 1] / 1e6}


report = {"iterations_per_sample": rounds * len(fixtures), "samples": repetitions,
          "result_sha256": hashlib.sha256(expected).hexdigest(),
          "result_bytes": len(expected), "counter_hz": samples["arm64"][0][2], "series_errors": errors,
          "summary": {name: {"compute": stats([x[0] for x in rows]),
                              "end_to_end": stats([x[1] for x in rows])}
                      for name, rows in samples.items()}}
text = json.dumps(report, indent=2)
(out / "results.json").write_text(text + "\n")
print(text)
PY
