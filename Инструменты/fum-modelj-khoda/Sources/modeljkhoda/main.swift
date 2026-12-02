import Darwin
import Foundation
import chteniyemodelikhoda

let pokazatjAvtora = CommandLine.arguments.dropFirst().first == "--avtor"
let argumentyi = pokazatjAvtora ? Array(CommandLine.arguments.dropFirst()) : CommandLine.arguments
guard argumentyi.count == 4, let zadacha = UUID(uuidString: argumentyi[2]),
      let khod = UUID(uuidString: argumentyi[3]) else {
    FileHandle.standardError.write(Data("Ispoljzovaniye: fum-modelj-khoda [--avtor] <absolyutnyij-JSONL> <UUID-zadachi> <UUID-khoda>\n".utf8))
    exit(2)
}
if let atributy = try? ModeljKhoda.prochitatj(putj: argumentyi[1], zadacha: zadacha, khod: khod) {
    print(pokazatjAvtora ? atributy.imyaAvtora : atributy.modelj)
} else {
    print("UNKNOWN")
    exit(1)
}
