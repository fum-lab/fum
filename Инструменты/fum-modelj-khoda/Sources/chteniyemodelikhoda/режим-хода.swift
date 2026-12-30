import Darwin
import Foundation
import SQLite3

// Адаптер метаданных Codex. Из БД выходят только значения service_tier.
enum РежимХода {
    static func изЖурнала(путь: String, задача: UUID, ход: UUID, модель: String) -> [String] {
        var сеансы = URL(fileURLWithPath: путь)
        // sessions/ГГГГ/ММ/ДД/журнал.jsonl
        for _ in 0..<4 { сеансы.deleteLastPathComponent() }
        guard сеансы.lastPathComponent == "sessions" else { return [] }
        let файл = сеансы.deletingLastPathComponent().appendingPathComponent("logs_2.sqlite").path
        var сведения = stat()
        guard lstat(файл, &сведения) == 0, сведения.st_mode & S_IFMT == S_IFREG,
              сведения.st_uid == getuid() else { return [] }

        var база: OpaquePointer?
        defer { sqlite3_close(база) }
        guard sqlite3_open_v2(файл, &база, SQLITE_OPEN_READONLY | SQLITE_OPEN_NOFOLLOW, nil) == SQLITE_OK
        else { return [] }
        let запрос = """
            WITH метки AS (
                SELECT substr(feedback_log_body, instr(feedback_log_body, ' tags_json=') + length(' tags_json=')) AS данные
                FROM logs
                WHERE thread_id = ?1 AND target = 'feedback_tags'
                  AND instr(feedback_log_body, ?2) > 0
                  AND instr(feedback_log_body, ' tags_json=') > 0
            )
            SELECT DISTINCT CASE WHEN json_valid(данные) THEN json_extract(данные, '$.service_tier') END
            FROM метки
            """
        var чтение: OpaquePointer?
        defer { sqlite3_finalize(чтение) }
        guard sqlite3_prepare_v2(база, запрос, -1, &чтение, nil) == SQLITE_OK else { return [] }
        let ввод = ":run_sampling_request{turn_id=\(ход.uuidString.lowercased()) model=\(модель) "
        let копия = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
        guard sqlite3_bind_text(чтение, 1, задача.uuidString.lowercased(), -1, копия) == SQLITE_OK,
              sqlite3_bind_text(чтение, 2, ввод, -1, копия) == SQLITE_OK else { return [] }
        var значения: [String] = []
        while true {
            switch sqlite3_step(чтение) {
            case SQLITE_ROW:
                guard sqlite3_column_type(чтение, 0) == SQLITE_TEXT,
                      let байты = sqlite3_column_text(чтение, 0) else { return [""] }
                let длина = Int(sqlite3_column_bytes(чтение, 0))
                значения.append(String(decoding: UnsafeBufferPointer(start: байты, count: длина), as: UTF8.self))
            case SQLITE_DONE: return значения
            default: return [""]
            }
        }
    }
}
