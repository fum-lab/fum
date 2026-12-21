import Testing
@testable import ФоноваяКарточка

@Test func имяФона() throws {
    #expect(try ветка("fuma-latn-ru") == "fum-lab/fum/fuma-latn-ru")
    for имя in ["", "master", "a/b", "-x", "a..b", "A", "test\n", String(repeating: "a", count: 101)] {
        #expect(throws: (any Error).self) { try ветка(имя) }
    }
}
