import Darwin
import Foundation
import chteniyemodelikhoda

let argumentyi = CommandLine.arguments
guard argumentyi.count == 4, let zadacha = UUID(uuidString: argumentyi[2]),
      let khod = UUID(uuidString: argumentyi[3]) else {
    FileHandle.standardError.write(Data("Ispoljzovaniye: fum-modelj-khoda <absolyutnyij-JSONL> <UUID-zadachi> <UUID-khoda>\n".utf8))
    exit(2)
}
if let modelj = try? ModeljKhoda.prochitatj(putj: argumentyi[1], zadacha: zadacha, khod: khod) {
    print(modelj)
} else {
    print("UNKNOWN")
    exit(1)
}
