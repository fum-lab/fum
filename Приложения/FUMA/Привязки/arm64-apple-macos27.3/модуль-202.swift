// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreTransferable
import Foundation

extension КаталогAPI {
    mutating func модуль202() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreTransferable.AttributedString.suggestedFilename(Foundation.AttributedString)", "String?", "{ $0.suggestedFilename } as @Sendable (Foundation.AttributedString) -> String?", { $0.suggestedFilename } as @Sendable (Foundation.AttributedString) -> String?)
        добавить("CoreTransferable.Data.!=(Foundation.Data,Foundation.Data)", "Bool", "{ $0 != $1 } as @Sendable (Foundation.Data, Foundation.Data) -> Bool", { $0 != $1 } as @Sendable (Foundation.Data, Foundation.Data) -> Bool)
        добавить("CoreTransferable.Data.isEmpty(Foundation.Data)", "Bool", "{ $0.isEmpty } as @Sendable (Foundation.Data) -> Bool", { $0.isEmpty } as @Sendable (Foundation.Data) -> Bool)
        добавитьИзменение("CoreTransferable.Data.removeAll(Foundation.Data,Bool) mutating", "Void", "{ $0.removeAll(keepingCapacity: $1) } as @Sendable (inout Foundation.Data, Bool) -> Void", { $0.removeAll(keepingCapacity: $1) } as @Sendable (inout Foundation.Data, Bool) -> Void)
        добавитьИзменение("CoreTransferable.Data.removeFirst(Foundation.Data,Int) mutating", "Void", "{ $0.removeFirst($1) } as @Sendable (inout Foundation.Data, Int) -> Void", { $0.removeFirst($1) } as @Sendable (inout Foundation.Data, Int) -> Void)
        добавитьИзменение("CoreTransferable.Data.removeLast(Foundation.Data,Int) mutating", "Void", "{ $0.removeLast($1) } as @Sendable (inout Foundation.Data, Int) -> Void", { $0.removeLast($1) } as @Sendable (inout Foundation.Data, Int) -> Void)
        добавитьИзменение("CoreTransferable.Data.reserveCapacity(Foundation.Data,Int) mutating", "Void", "{ $0.reserveCapacity($1) } as @Sendable (inout Foundation.Data, Int) -> Void", { $0.reserveCapacity($1) } as @Sendable (inout Foundation.Data, Int) -> Void)
        добавитьИзменение("CoreTransferable.Data.reverse(Foundation.Data) mutating", "Void", "{ $0.reverse() } as @Sendable (inout Foundation.Data) -> Void", { $0.reverse() } as @Sendable (inout Foundation.Data) -> Void)
        добавитьИзменение("CoreTransferable.Data.shuffle(Foundation.Data) mutating", "Void", "{ $0.shuffle() } as @Sendable (inout Foundation.Data) -> Void", { $0.shuffle() } as @Sendable (inout Foundation.Data) -> Void)
        добавитьИзменение("CoreTransferable.Data.sort(Foundation.Data) mutating", "Void", "{ $0.sort() } as @Sendable (inout Foundation.Data) -> Void", { $0.sort() } as @Sendable (inout Foundation.Data) -> Void)
        добавить("CoreTransferable.Data.suggestedFilename(Foundation.Data)", "String?", "{ $0.suggestedFilename } as @Sendable (Foundation.Data) -> String?", { $0.suggestedFilename } as @Sendable (Foundation.Data) -> String?)
        добавить("CoreTransferable.Data.underestimatedCount(Foundation.Data)", "Int", "{ $0.underestimatedCount } as @Sendable (Foundation.Data) -> Int", { $0.underestimatedCount } as @Sendable (Foundation.Data) -> Int)
        добавить("CoreTransferable.ReceivedTransferredFile.file(ReceivedTransferredFile)", "Foundation.URL", "{ $0.file } as @Sendable (ReceivedTransferredFile) -> Foundation.URL", { $0.file } as @Sendable (ReceivedTransferredFile) -> Foundation.URL)
        добавить("CoreTransferable.ReceivedTransferredFile.isOriginalFile(ReceivedTransferredFile)", "Bool", "{ $0.isOriginalFile } as @Sendable (ReceivedTransferredFile) -> Bool", { $0.isOriginalFile } as @Sendable (ReceivedTransferredFile) -> Bool)
        добавить("CoreTransferable.SentTransferredFile.allowAccessingOriginalFile(SentTransferredFile)", "Bool", "{ $0.allowAccessingOriginalFile } as @Sendable (SentTransferredFile) -> Bool", { $0.allowAccessingOriginalFile } as @Sendable (SentTransferredFile) -> Bool)
        добавить("CoreTransferable.SentTransferredFile.file(SentTransferredFile)", "Foundation.URL", "{ $0.file } as @Sendable (SentTransferredFile) -> Foundation.URL", { $0.file } as @Sendable (SentTransferredFile) -> Foundation.URL)
        добавить("CoreTransferable.SentTransferredFile.init(Foundation.URL,allowAccessingOriginalFile:Bool)", "SentTransferredFile", "{ SentTransferredFile($0, allowAccessingOriginalFile: $1) } as @Sendable (Foundation.URL, Bool) -> SentTransferredFile", { SentTransferredFile($0, allowAccessingOriginalFile: $1) } as @Sendable (Foundation.URL, Bool) -> SentTransferredFile)
        добавить("CoreTransferable.String.suggestedFilename(String)", "String?", "{ $0.suggestedFilename } as @Sendable (String) -> String?", { $0.suggestedFilename } as @Sendable (String) -> String?)
        добавить("CoreTransferable.TransferRepresentationVisibility.!=(TransferRepresentationVisibility,TransferRepresentationVisibility)", "Bool", "{ $0 != $1 } as @Sendable (TransferRepresentationVisibility, TransferRepresentationVisibility) -> Bool", { $0 != $1 } as @Sendable (TransferRepresentationVisibility, TransferRepresentationVisibility) -> Bool)
        добавить("CoreTransferable.TransferRepresentationVisibility.==(TransferRepresentationVisibility,TransferRepresentationVisibility)", "Bool", "{ $0 == $1 } as @Sendable (TransferRepresentationVisibility, TransferRepresentationVisibility) -> Bool", { $0 == $1 } as @Sendable (TransferRepresentationVisibility, TransferRepresentationVisibility) -> Bool)
        добавить("CoreTransferable.TransferRepresentationVisibility.all()", "TransferRepresentationVisibility", "{ TransferRepresentationVisibility.all } as @Sendable () -> TransferRepresentationVisibility", { TransferRepresentationVisibility.all } as @Sendable () -> TransferRepresentationVisibility)
        добавить("CoreTransferable.TransferRepresentationVisibility.group()", "TransferRepresentationVisibility", "{ TransferRepresentationVisibility.group } as @Sendable () -> TransferRepresentationVisibility", { TransferRepresentationVisibility.group } as @Sendable () -> TransferRepresentationVisibility)
        добавить("CoreTransferable.TransferRepresentationVisibility.ownProcess()", "TransferRepresentationVisibility", "{ TransferRepresentationVisibility.ownProcess } as @Sendable () -> TransferRepresentationVisibility", { TransferRepresentationVisibility.ownProcess } as @Sendable () -> TransferRepresentationVisibility)
        добавить("CoreTransferable.URL.!=(Foundation.URL,Foundation.URL)", "Bool", "{ $0 != $1 } as @Sendable (Foundation.URL, Foundation.URL) -> Bool", { $0 != $1 } as @Sendable (Foundation.URL, Foundation.URL) -> Bool)
        добавить("CoreTransferable.URL.suggestedFilename(Foundation.URL)", "String?", "{ $0.suggestedFilename } as @Sendable (Foundation.URL) -> String?", { $0.suggestedFilename } as @Sendable (Foundation.URL) -> String?)
    }
}
