import Foundation
import Testing
@testable import kommit

@Test func сбойПривязанКРодителюИВетке() throws {
    let каталог = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try FileManager.default.createDirectory(at: каталог, withIntermediateDirectories: false)
    defer { try? FileManager.default.removeItem(at: каталог) }
    let repo = Repozitorij(korenj: каталог.path)
    _ = try repo.git("init", "-q")
    _ = try repo.git("-c", "user.name=Test", "-c", "user.email=test@example.org", "commit", "--allow-empty", "-m", "test")
    let oid = try repo.stroka(repo.git("rev-parse", "HEAD"))
    let сбой = СбойСборки(repo, "refs/heads/test", oid)
    #expect(try !сбой.есть())
    try сбой.записать()
    #expect(try сбой.есть())
    #expect(try !СбойСборки(repo, "refs/heads/other", oid).есть())
    #expect(try repo.stroka(repo.git("rev-parse", "HEAD")) == oid)
}
