// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import CoreLocation
import Foundation

extension КаталогAPI {
    mutating func бc080dfefc99d78bd34188aaf() {
        часть0()
    }

    private mutating func часть0() {
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostic.authorizationDenied(CLBackgroundActivitySession.Diagnostic)", "Bool", "{ $0.authorizationDenied } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool", { $0.authorizationDenied } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostic.authorizationDeniedGlobally(CLBackgroundActivitySession.Diagnostic)", "Bool", "{ $0.authorizationDeniedGlobally } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool", { $0.authorizationDeniedGlobally } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostic.authorizationRequestInProgress(CLBackgroundActivitySession.Diagnostic)", "Bool", "{ $0.authorizationRequestInProgress } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool", { $0.authorizationRequestInProgress } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostic.authorizationRestricted(CLBackgroundActivitySession.Diagnostic)", "Bool", "{ $0.authorizationRestricted } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool", { $0.authorizationRestricted } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostic.insufficientlyInUse(CLBackgroundActivitySession.Diagnostic)", "Bool", "{ $0.insufficientlyInUse } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool", { $0.insufficientlyInUse } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostic.serviceSessionRequired(CLBackgroundActivitySession.Diagnostic)", "Bool", "{ $0.serviceSessionRequired } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool", { $0.serviceSessionRequired } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostic) -> Bool, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.Diagnostics.makeAsyncIterator(CLBackgroundActivitySession.Diagnostics)", "CLBackgroundActivitySession.Diagnostics.Iterator", "{ $0.makeAsyncIterator() } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostics) -> CLBackgroundActivitySession.Diagnostics.Iterator", { $0.makeAsyncIterator() } as @MainActor @Sendable (CLBackgroundActivitySession.Diagnostics) -> CLBackgroundActivitySession.Diagnostics.Iterator, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.diagnostics(CLBackgroundActivitySession)", "CLBackgroundActivitySession.Diagnostics", "{ $0.diagnostics } as @MainActor @Sendable (CLBackgroundActivitySession) -> CLBackgroundActivitySession.Diagnostics", { $0.diagnostics } as @MainActor @Sendable (CLBackgroundActivitySession) -> CLBackgroundActivitySession.Diagnostics, главныйАктор: true)
        добавить("CoreLocation.CLBackgroundActivitySession.init()", "CLBackgroundActivitySession", "{ CLBackgroundActivitySession() } as @Sendable () -> CLBackgroundActivitySession", { CLBackgroundActivitySession() } as @Sendable () -> CLBackgroundActivitySession)
        добавить("CoreLocation.CLBackgroundActivitySession.invalidate(CLBackgroundActivitySession)", "Void", "{ $0.invalidate() } as @Sendable (CLBackgroundActivitySession) -> Void", { $0.invalidate() } as @Sendable (CLBackgroundActivitySession) -> Void)
        добавить("CoreLocation.CLLocationManager.showsBackgroundLocationIndicator(CLLocationManager)", "Bool", "{ $0.showsBackgroundLocationIndicator } as @MainActor @Sendable (CLLocationManager) -> Bool", { $0.showsBackgroundLocationIndicator } as @MainActor @Sendable (CLLocationManager) -> Bool, главныйАктор: true)
        добавитьИзменение("CoreLocation.CLLocationManager.showsBackgroundLocationIndicator(CLLocationManager,Bool) set", "Void", "{ $0.showsBackgroundLocationIndicator = $1 } as @MainActor @Sendable (inout CLLocationManager, Bool) -> Void", { $0.showsBackgroundLocationIndicator = $1 } as @MainActor @Sendable (inout CLLocationManager, Bool) -> Void, главныйАктор: true)
        добавить("CoreLocation.CLServiceSession.AuthorizationRequirement.always()", "CLServiceSession.AuthorizationRequirement", "{ CLServiceSession.AuthorizationRequirement.always } as @MainActor @Sendable () -> CLServiceSession.AuthorizationRequirement", { CLServiceSession.AuthorizationRequirement.always } as @MainActor @Sendable () -> CLServiceSession.AuthorizationRequirement, главныйАктор: true)
    }
}
