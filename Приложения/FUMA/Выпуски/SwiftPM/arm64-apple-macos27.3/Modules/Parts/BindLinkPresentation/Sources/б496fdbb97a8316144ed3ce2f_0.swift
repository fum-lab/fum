// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
#if arch(arm64) && compiler(>=6.4) && canImport(AccessoryAccess)
import БиблиотекаSDK
// Создано генератором фум-привязки из карточек API.
import Foundation
import LinkPresentation

@available(macOS 27.3, *)
extension ПоставщикSDK {
    mutating func б496fdbb97a8316144ed3ce2f_0() {
        часть0()
        часть48()
    }

    private mutating func часть0() {
        добавить("LinkPresentation.LPError.!=(LPError,LPError)", "Bool", "{ $0 != $1 } as @Sendable (LPError, LPError) -> Bool", { $0 != $1 } as @Sendable (LPError, LPError) -> Bool)
        добавить("LinkPresentation.LPError.==(LPError,LPError)", "Bool", "{ $0 == $1 } as @Sendable (LPError, LPError) -> Bool", { $0 == $1 } as @Sendable (LPError, LPError) -> Bool)
        добавить("LinkPresentation.LPError.Code.!=(LPError.Code,LPError.Code)", "Bool", "{ $0 != $1 } as @Sendable (LPError.Code, LPError.Code) -> Bool", { $0 != $1 } as @Sendable (LPError.Code, LPError.Code) -> Bool)
        добавить("LinkPresentation.LPError.Code.hashValue(LPError.Code)", "Int", "{ $0.hashValue } as @Sendable (LPError.Code) -> Int", { $0.hashValue } as @Sendable (LPError.Code) -> Int)
        добавить("LinkPresentation.LPError.Code.init(rawValue:Int)", "LPError.Code?", "{ LPError.Code(rawValue: $0) } as @Sendable (Int) -> LPError.Code?", { LPError.Code(rawValue: $0) } as @Sendable (Int) -> LPError.Code?)
        добавить("LinkPresentation.LPError.Code.metadataFetchCancelled()", "LPError.Code", "{ LPError.Code.metadataFetchCancelled } as @Sendable () -> LPError.Code", { LPError.Code.metadataFetchCancelled } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.Code.metadataFetchFailed()", "LPError.Code", "{ LPError.Code.metadataFetchFailed } as @Sendable () -> LPError.Code", { LPError.Code.metadataFetchFailed } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.Code.metadataFetchNotAllowed()", "LPError.Code", "{ LPError.Code.metadataFetchNotAllowed } as @Sendable () -> LPError.Code", { LPError.Code.metadataFetchNotAllowed } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.Code.metadataFetchTimedOut()", "LPError.Code", "{ LPError.Code.metadataFetchTimedOut } as @Sendable () -> LPError.Code", { LPError.Code.metadataFetchTimedOut } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.Code.unknown()", "LPError.Code", "{ LPError.Code.unknown } as @Sendable () -> LPError.Code", { LPError.Code.unknown } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.errorCode(LPError)", "Int", "{ $0.errorCode } as @Sendable (LPError) -> Int", { $0.errorCode } as @Sendable (LPError) -> Int)
        добавить("LinkPresentation.LPError.errorDomain()", "String", "{ LPError.errorDomain } as @Sendable () -> String", { LPError.errorDomain } as @Sendable () -> String)
        добавить("LinkPresentation.LPError.hashValue(LPError)", "Int", "{ $0.hashValue } as @Sendable (LPError) -> Int", { $0.hashValue } as @Sendable (LPError) -> Int)
        добавить("LinkPresentation.LPError.localizedDescription(LPError)", "String", "{ $0.localizedDescription } as @Sendable (LPError) -> String", { $0.localizedDescription } as @Sendable (LPError) -> String)
        добавить("LinkPresentation.LPError.metadataFetchCancelled()", "LPError.Code", "{ LPError.metadataFetchCancelled } as @Sendable () -> LPError.Code", { LPError.metadataFetchCancelled } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.metadataFetchFailed()", "LPError.Code", "{ LPError.metadataFetchFailed } as @Sendable () -> LPError.Code", { LPError.metadataFetchFailed } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.metadataFetchNotAllowed()", "LPError.Code", "{ LPError.metadataFetchNotAllowed } as @Sendable () -> LPError.Code", { LPError.metadataFetchNotAllowed } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.metadataFetchTimedOut()", "LPError.Code", "{ LPError.metadataFetchTimedOut } as @Sendable () -> LPError.Code", { LPError.metadataFetchTimedOut } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPError.unknown()", "LPError.Code", "{ LPError.unknown } as @Sendable () -> LPError.Code", { LPError.unknown } as @Sendable () -> LPError.Code)
        добавить("LinkPresentation.LPErrorDomain() get", "String", "{ LinkPresentation.LPErrorDomain } as @Sendable () -> String", { LinkPresentation.LPErrorDomain } as @Sendable () -> String)
        добавить("LinkPresentation.LPLinkMetadata.iconProvider(LPLinkMetadata)", "Foundation.NSItemProvider?", "{ $0.iconProvider } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.NSItemProvider?", { $0.iconProvider } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.NSItemProvider?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.iconProvider(LPLinkMetadata,Foundation.NSItemProvider?) set", "Void", "{ $0.iconProvider = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.NSItemProvider?) -> Void", { $0.iconProvider = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.NSItemProvider?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.imageProvider(LPLinkMetadata)", "Foundation.NSItemProvider?", "{ $0.imageProvider } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.NSItemProvider?", { $0.imageProvider } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.NSItemProvider?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.imageProvider(LPLinkMetadata,Foundation.NSItemProvider?) set", "Void", "{ $0.imageProvider = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.NSItemProvider?) -> Void", { $0.imageProvider = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.NSItemProvider?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.init(coder:Foundation.NSCoder)", "LPLinkMetadata?", "{ LPLinkMetadata(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> LPLinkMetadata?", { LPLinkMetadata(coder: $0) } as @MainActor @Sendable (Foundation.NSCoder) -> LPLinkMetadata?, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.originalURL(LPLinkMetadata)", "Foundation.URL?", "{ $0.originalURL } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.URL?", { $0.originalURL } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.originalURL(LPLinkMetadata,Foundation.URL?) set", "Void", "{ $0.originalURL = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.URL?) -> Void", { $0.originalURL = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.remoteVideoURL(LPLinkMetadata)", "Foundation.URL?", "{ $0.remoteVideoURL } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.URL?", { $0.remoteVideoURL } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.remoteVideoURL(LPLinkMetadata,Foundation.URL?) set", "Void", "{ $0.remoteVideoURL = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.URL?) -> Void", { $0.remoteVideoURL = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.title(LPLinkMetadata)", "String?", "{ $0.title } as @MainActor @Sendable (LPLinkMetadata) -> String?", { $0.title } as @MainActor @Sendable (LPLinkMetadata) -> String?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.title(LPLinkMetadata,String?) set", "Void", "{ $0.title = $1 } as @MainActor @Sendable (inout LPLinkMetadata, String?) -> Void", { $0.title = $1 } as @MainActor @Sendable (inout LPLinkMetadata, String?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.url(LPLinkMetadata)", "Foundation.URL?", "{ $0.url } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.URL?", { $0.url } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.URL?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.url(LPLinkMetadata,Foundation.URL?) set", "Void", "{ $0.url = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.URL?) -> Void", { $0.url = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.URL?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkMetadata.videoProvider(LPLinkMetadata)", "Foundation.NSItemProvider?", "{ $0.videoProvider } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.NSItemProvider?", { $0.videoProvider } as @MainActor @Sendable (LPLinkMetadata) -> Foundation.NSItemProvider?, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkMetadata.videoProvider(LPLinkMetadata,Foundation.NSItemProvider?) set", "Void", "{ $0.videoProvider = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.NSItemProvider?) -> Void", { $0.videoProvider = $1 } as @MainActor @Sendable (inout LPLinkMetadata, Foundation.NSItemProvider?) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPLinkView.init(metadata:LPLinkMetadata)", "LPLinkView", "{ LPLinkView(metadata: $0) } as @MainActor @Sendable (LPLinkMetadata) -> LPLinkView", { LPLinkView(metadata: $0) } as @MainActor @Sendable (LPLinkMetadata) -> LPLinkView, главныйАктор: true)
        добавить("LinkPresentation.LPLinkView.init(url:Foundation.URL)", "LPLinkView", "{ LPLinkView(url: $0) } as @MainActor @Sendable (Foundation.URL) -> LPLinkView", { LPLinkView(url: $0) } as @MainActor @Sendable (Foundation.URL) -> LPLinkView, главныйАктор: true)
        добавить("LinkPresentation.LPLinkView.metadata(LPLinkView)", "LPLinkMetadata", "{ $0.metadata } as @MainActor @Sendable (LPLinkView) -> LPLinkMetadata", { $0.metadata } as @MainActor @Sendable (LPLinkView) -> LPLinkMetadata, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPLinkView.metadata(LPLinkView,LPLinkMetadata) set", "Void", "{ $0.metadata = $1 } as @MainActor @Sendable (inout LPLinkView, LPLinkMetadata) -> Void", { $0.metadata = $1 } as @MainActor @Sendable (inout LPLinkView, LPLinkMetadata) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPMetadataProvider.cancel(LPMetadataProvider)", "Void", "{ $0.cancel() } as @MainActor @Sendable (LPMetadataProvider) -> Void", { $0.cancel() } as @MainActor @Sendable (LPMetadataProvider) -> Void, главныйАктор: true)
        добавить("LinkPresentation.LPMetadataProvider.shouldFetchSubresources(LPMetadataProvider)", "Bool", "{ $0.shouldFetchSubresources } as @MainActor @Sendable (LPMetadataProvider) -> Bool", { $0.shouldFetchSubresources } as @MainActor @Sendable (LPMetadataProvider) -> Bool, главныйАктор: true)
        добавитьИзменение("LinkPresentation.LPMetadataProvider.shouldFetchSubresources(LPMetadataProvider,Bool) set", "Void", "{ $0.shouldFetchSubresources = $1 } as @MainActor @Sendable (inout LPMetadataProvider, Bool) -> Void", { $0.shouldFetchSubresources = $1 } as @MainActor @Sendable (inout LPMetadataProvider, Bool) -> Void, главныйАктор: true)
        добавитьОжидание("LinkPresentation.LPMetadataProvider.startFetchingMetadata(LPMetadataProvider,Foundation.URL) async throws", "LPLinkMetadata", "{ try await $0.startFetchingMetadata(for: $1) } as @MainActor @Sendable (LPMetadataProvider, Foundation.URL) async throws -> LPLinkMetadata", { try await $0.startFetchingMetadata(for: $1) } as @MainActor @Sendable (LPMetadataProvider, Foundation.URL) async throws -> LPLinkMetadata, главныйАктор: true)
        добавитьОжидание("LinkPresentation.LPMetadataProvider.startFetchingMetadata(LPMetadataProvider,Foundation.URLRequest) async throws", "LPLinkMetadata", "{ try await $0.startFetchingMetadata(for: $1) } as @MainActor @Sendable (LPMetadataProvider, Foundation.URLRequest) async throws -> LPLinkMetadata", { try await $0.startFetchingMetadata(for: $1) } as @MainActor @Sendable (LPMetadataProvider, Foundation.URLRequest) async throws -> LPLinkMetadata, главныйАктор: true)
        добавить("LinkPresentation.LinkMetadata.Attachment.icon()", "LinkMetadata.Attachment", "{ LinkMetadata.Attachment.icon } as @Sendable () -> LinkMetadata.Attachment", { LinkMetadata.Attachment.icon } as @Sendable () -> LinkMetadata.Attachment)
        добавить("LinkPresentation.LinkMetadata.Attachment.image()", "LinkMetadata.Attachment", "{ LinkMetadata.Attachment.image } as @Sendable () -> LinkMetadata.Attachment", { LinkMetadata.Attachment.image } as @Sendable () -> LinkMetadata.Attachment)
        добавить("LinkPresentation.LinkMetadata.Attachment.video()", "LinkMetadata.Attachment", "{ LinkMetadata.Attachment.video } as @Sendable () -> LinkMetadata.Attachment", { LinkMetadata.Attachment.video } as @Sendable () -> LinkMetadata.Attachment)
        добавить("LinkPresentation.LinkMetadata.init(url:Foundation.URL)", "LinkMetadata", "{ LinkMetadata(url: $0) } as @Sendable (Foundation.URL) -> LinkMetadata", { LinkMetadata(url: $0) } as @Sendable (Foundation.URL) -> LinkMetadata)
    }

    private mutating func часть48() {
        добавить("LinkPresentation.LinkMetadata.originalURL(LinkMetadata)", "Foundation.URL", "{ $0.originalURL } as @Sendable (LinkMetadata) -> Foundation.URL", { $0.originalURL } as @Sendable (LinkMetadata) -> Foundation.URL)
        добавитьИзменение("LinkPresentation.LinkMetadata.originalURL(LinkMetadata,Foundation.URL) set", "Void", "{ $0.originalURL = $1 } as @Sendable (inout LinkMetadata, Foundation.URL) -> Void", { $0.originalURL = $1 } as @Sendable (inout LinkMetadata, Foundation.URL) -> Void)
        добавить("LinkPresentation.LinkMetadata.remoteVideo(LinkMetadata)", "Foundation.URL?", "{ $0.remoteVideo } as @Sendable (LinkMetadata) -> Foundation.URL?", { $0.remoteVideo } as @Sendable (LinkMetadata) -> Foundation.URL?)
        добавитьИзменение("LinkPresentation.LinkMetadata.remoteVideo(LinkMetadata,Foundation.URL?) set", "Void", "{ $0.remoteVideo = $1 } as @Sendable (inout LinkMetadata, Foundation.URL?) -> Void", { $0.remoteVideo = $1 } as @Sendable (inout LinkMetadata, Foundation.URL?) -> Void)
        добавить("LinkPresentation.LinkMetadata.suggestedFilename(LinkMetadata)", "String?", "{ $0.suggestedFilename } as @Sendable (LinkMetadata) -> String?", { $0.suggestedFilename } as @Sendable (LinkMetadata) -> String?)
        добавить("LinkPresentation.LinkMetadata.title(LinkMetadata)", "String?", "{ $0.title } as @Sendable (LinkMetadata) -> String?", { $0.title } as @Sendable (LinkMetadata) -> String?)
        добавитьИзменение("LinkPresentation.LinkMetadata.title(LinkMetadata,String?) set", "Void", "{ $0.title = $1 } as @Sendable (inout LinkMetadata, String?) -> Void", { $0.title = $1 } as @Sendable (inout LinkMetadata, String?) -> Void)
        добавить("LinkPresentation.LinkMetadata.url(LinkMetadata)", "Foundation.URL", "{ $0.url } as @Sendable (LinkMetadata) -> Foundation.URL", { $0.url } as @Sendable (LinkMetadata) -> Foundation.URL)
        добавитьИзменение("LinkPresentation.LinkMetadata.url(LinkMetadata,Foundation.URL) set", "Void", "{ $0.url = $1 } as @Sendable (inout LinkMetadata, Foundation.URL) -> Void", { $0.url = $1 } as @Sendable (inout LinkMetadata, Foundation.URL) -> Void)
    }
}
#endif
