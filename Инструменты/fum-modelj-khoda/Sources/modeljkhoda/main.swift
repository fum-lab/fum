import Darwin
import Foundation
import chteniyemodelikhoda

var argumentyi = Array(CommandLine.arguments.dropFirst())
let архив = argumentyi.first == "--archive"
if архив { argumentyi.removeFirst() }
let pokazatjAvtora = argumentyi.first == "--avtor"
let diagnostika = argumentyi.first == "--diagnostika"
if pokazatjAvtora || diagnostika { argumentyi.removeFirst() }
guard argumentyi.count == 3, let zadacha = UUID(uuidString: argumentyi[1]),
      let khod = UUID(uuidString: argumentyi[2]) else {
    FileHandle.standardError.write(Data("Ispoljzovaniye: fum-modelj-khoda [--avtor|--diagnostika] <absolyutnyij-JSONL> <UUID-zadachi> <UUID-khoda>\n".utf8))
    exit(2)
}
var prichina = "metadata-invalid"
if let atributy = try? ModeljKhoda.prochitatj(putj: argumentyi[0], zadacha: zadacha, khod: khod,
                                            сейчас: архив ? nil : Date(), diagnostika: { prichina = $0 }) {
    print(pokazatjAvtora ? atributy.imyaAvtora : atributy.modelj)
} else {
    if diagnostika { FileHandle.standardError.write(Data("\(prichina)\n".utf8)) }
    print("UNKNOWN")
    exit(1)
}
