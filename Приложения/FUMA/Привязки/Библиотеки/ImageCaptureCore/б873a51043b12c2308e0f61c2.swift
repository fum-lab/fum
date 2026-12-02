// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import ImageCaptureCore

extension КаталогAPI {
    mutating func б873a51043b12c2308e0f61c2() {
        часть0()
    }

    private mutating func часть0() {
        добавить("ImageCaptureCore.ICAuthorizationStatus.authorized()", "ICAuthorizationStatus", "{ ICAuthorizationStatus.authorized } as @Sendable () -> ICAuthorizationStatus", { ICAuthorizationStatus.authorized } as @Sendable () -> ICAuthorizationStatus)
        добавить("ImageCaptureCore.ICAuthorizationStatus.denied()", "ICAuthorizationStatus", "{ ICAuthorizationStatus.denied } as @Sendable () -> ICAuthorizationStatus", { ICAuthorizationStatus.denied } as @Sendable () -> ICAuthorizationStatus)
        добавить("ImageCaptureCore.ICAuthorizationStatus.notDetermined()", "ICAuthorizationStatus", "{ ICAuthorizationStatus.notDetermined } as @Sendable () -> ICAuthorizationStatus", { ICAuthorizationStatus.notDetermined } as @Sendable () -> ICAuthorizationStatus)
        добавить("ImageCaptureCore.ICAuthorizationStatus.restricted()", "ICAuthorizationStatus", "{ ICAuthorizationStatus.restricted } as @Sendable () -> ICAuthorizationStatus", { ICAuthorizationStatus.restricted } as @Sendable () -> ICAuthorizationStatus)
        добавить("ImageCaptureCore.ICDeviceBrowser.contentsAuthorizationStatus(ICDeviceBrowser)", "ICAuthorizationStatus", "{ $0.contentsAuthorizationStatus } as @MainActor @Sendable (ICDeviceBrowser) -> ICAuthorizationStatus", { $0.contentsAuthorizationStatus } as @MainActor @Sendable (ICDeviceBrowser) -> ICAuthorizationStatus, главныйАктор: true)
        добавить("ImageCaptureCore.ICDeviceBrowser.controlAuthorizationStatus(ICDeviceBrowser)", "ICAuthorizationStatus", "{ $0.controlAuthorizationStatus } as @MainActor @Sendable (ICDeviceBrowser) -> ICAuthorizationStatus", { $0.controlAuthorizationStatus } as @MainActor @Sendable (ICDeviceBrowser) -> ICAuthorizationStatus, главныйАктор: true)
        добавить("ImageCaptureCore.ICDeviceBrowser.isSuspended(ICDeviceBrowser)", "Bool", "{ $0.isSuspended } as @MainActor @Sendable (ICDeviceBrowser) -> Bool", { $0.isSuspended } as @MainActor @Sendable (ICDeviceBrowser) -> Bool, главныйАктор: true)
        добавитьОжидание("ImageCaptureCore.ICDeviceBrowser.requestContentsAuthorization(ICDeviceBrowser) async", "ICAuthorizationStatus", "{ await $0.requestContentsAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus", { await $0.requestContentsAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus, главныйАктор: true)
        добавитьОжидание("ImageCaptureCore.ICDeviceBrowser.requestControlAuthorization(ICDeviceBrowser) async", "ICAuthorizationStatus", "{ await $0.requestControlAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus", { await $0.requestControlAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus, главныйАктор: true)
        добавитьОжидание("ImageCaptureCore.ICDeviceBrowser.resetContentsAuthorization(ICDeviceBrowser) async", "ICAuthorizationStatus", "{ await $0.resetContentsAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus", { await $0.resetContentsAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus, главныйАктор: true)
        добавитьОжидание("ImageCaptureCore.ICDeviceBrowser.resetControlAuthorization(ICDeviceBrowser) async", "ICAuthorizationStatus", "{ await $0.resetControlAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus", { await $0.resetControlAuthorization() } as @MainActor @Sendable (ICDeviceBrowser) async -> ICAuthorizationStatus, главныйАктор: true)
        добавить("ImageCaptureCore.ICDeviceTransport.transportTypeExFAT()", "ICDeviceTransport", "{ ICDeviceTransport.transportTypeExFAT } as @Sendable () -> ICDeviceTransport", { ICDeviceTransport.transportTypeExFAT } as @Sendable () -> ICDeviceTransport)
    }
}
