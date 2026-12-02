// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import AppIntents
import Foundation
import VisualIntelligence

extension КаталогAPI {
    mutating func б07588bff2ad084bce8462152() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisualIntelligence.SemanticContentDescriptor.displayRepresentation(SemanticContentDescriptor)", "AppIntents.DisplayRepresentation", "{ $0.displayRepresentation } as @Sendable (SemanticContentDescriptor) -> AppIntents.DisplayRepresentation", { $0.displayRepresentation } as @Sendable (SemanticContentDescriptor) -> AppIntents.DisplayRepresentation, зависимости: ["AppIntents"])
        добавить("VisualIntelligence.SemanticContentDescriptor.makeExpression(SemanticContentDescriptor)", "AppIntents.IntentValueExpression", "{ $0.makeExpression() } as @Sendable (SemanticContentDescriptor) -> AppIntents.IntentValueExpression", { $0.makeExpression() } as @Sendable (SemanticContentDescriptor) -> AppIntents.IntentValueExpression, зависимости: ["AppIntents"])
        добавить("VisualIntelligence.SemanticContentDescriptor.typeDisplayRepresentation()", "AppIntents.TypeDisplayRepresentation", "{ SemanticContentDescriptor.typeDisplayRepresentation } as @Sendable () -> AppIntents.TypeDisplayRepresentation", { SemanticContentDescriptor.typeDisplayRepresentation } as @Sendable () -> AppIntents.TypeDisplayRepresentation, зависимости: ["AppIntents"])
    }
}
