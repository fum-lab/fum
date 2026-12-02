// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import VisualIntelligence

extension КаталогAPI {
    mutating func бec900e4711bde4ced6ac3a69() {
        часть0()
    }

    private mutating func часть0() {
        добавить("VisualIntelligence.SemanticContentDescriptor.description(SemanticContentDescriptor)", "String", "{ $0.description } as @Sendable (SemanticContentDescriptor) -> String", { $0.description } as @Sendable (SemanticContentDescriptor) -> String)
        добавить("VisualIntelligence.SemanticContentDescriptor.labels(SemanticContentDescriptor)", "[String]", "{ $0.labels } as @Sendable (SemanticContentDescriptor) -> [String]", { $0.labels } as @Sendable (SemanticContentDescriptor) -> [String])
        добавить("VisualIntelligence.SemanticContentDescriptor.localizedStringResource(SemanticContentDescriptor)", "Foundation.LocalizedStringResource", "{ $0.localizedStringResource } as @Sendable (SemanticContentDescriptor) -> Foundation.LocalizedStringResource", { $0.localizedStringResource } as @Sendable (SemanticContentDescriptor) -> Foundation.LocalizedStringResource)
        добавить("VisualIntelligence.SemanticContentDescriptor.persistentIdentifier()", "String", "{ SemanticContentDescriptor.persistentIdentifier } as @Sendable () -> String", { SemanticContentDescriptor.persistentIdentifier } as @Sendable () -> String)
    }
}
