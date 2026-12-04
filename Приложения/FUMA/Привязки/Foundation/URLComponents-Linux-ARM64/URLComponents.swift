// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
// Создано генератором фум-привязки из карточек API.
import Foundation
import FoundationEssentials

extension КаталогAPI {
    mutating func `подключитьURLComponentsLinux`() {
        часть0()
    }

    private mutating func часть0() {
        добавить("FoundationEssentials.URLComponents.!=(URLComponents,URLComponents)", "Bool", "{ $0 != $1 } as @Sendable (URLComponents, URLComponents) -> Bool", { $0 != $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
        добавить("FoundationEssentials.URLComponents.==(URLComponents,URLComponents)", "Bool", "{ $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool", { $0 == $1 } as @Sendable (URLComponents, URLComponents) -> Bool)
        добавить("FoundationEssentials.URLComponents.fragment(URLComponents)", "String?", "{ $0.fragment } as @Sendable (URLComponents) -> String?", { $0.fragment } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.host(URLComponents)", "String?", "{ $0.host } as @Sendable (URLComponents) -> String?", { $0.host } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.init()", "URLComponents", "{ URLComponents() } as @Sendable () -> URLComponents", { URLComponents() } as @Sendable () -> URLComponents)
        добавить("FoundationEssentials.URLComponents.init(string:String)", "URLComponents?", "{ URLComponents(string: $0) } as @Sendable (String) -> URLComponents?", { URLComponents(string: $0) } as @Sendable (String) -> URLComponents?)
        добавить("FoundationEssentials.URLComponents.init(string:String,encodingInvalidCharacters:Bool)", "URLComponents?", "{ URLComponents(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URLComponents?", { URLComponents(string: $0, encodingInvalidCharacters: $1) } as @Sendable (String, Bool) -> URLComponents?)
        добавить("FoundationEssentials.URLComponents.password(URLComponents)", "String?", "{ $0.password } as @Sendable (URLComponents) -> String?", { $0.password } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.path(URLComponents)", "String", "{ $0.path } as @Sendable (URLComponents) -> String", { $0.path } as @Sendable (URLComponents) -> String)
        добавить("FoundationEssentials.URLComponents.percentEncodedFragment(URLComponents)", "String?", "{ $0.percentEncodedFragment } as @Sendable (URLComponents) -> String?", { $0.percentEncodedFragment } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.percentEncodedPassword(URLComponents)", "String?", "{ $0.percentEncodedPassword } as @Sendable (URLComponents) -> String?", { $0.percentEncodedPassword } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.percentEncodedPath(URLComponents)", "String", "{ $0.percentEncodedPath } as @Sendable (URLComponents) -> String", { $0.percentEncodedPath } as @Sendable (URLComponents) -> String)
        добавить("FoundationEssentials.URLComponents.percentEncodedQuery(URLComponents)", "String?", "{ $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?", { $0.percentEncodedQuery } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.percentEncodedUser(URLComponents)", "String?", "{ $0.percentEncodedUser } as @Sendable (URLComponents) -> String?", { $0.percentEncodedUser } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.port(URLComponents)", "Int?", "{ $0.port } as @Sendable (URLComponents) -> Int?", { $0.port } as @Sendable (URLComponents) -> Int?)
        добавить("FoundationEssentials.URLComponents.query(URLComponents)", "String?", "{ $0.query } as @Sendable (URLComponents) -> String?", { $0.query } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.scheme(URLComponents)", "String?", "{ $0.scheme } as @Sendable (URLComponents) -> String?", { $0.scheme } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.string(URLComponents)", "String?", "{ $0.string } as @Sendable (URLComponents) -> String?", { $0.string } as @Sendable (URLComponents) -> String?)
        добавить("FoundationEssentials.URLComponents.url(URLComponents)", "URL?", "{ $0.url } as @Sendable (URLComponents) -> URL?", { $0.url } as @Sendable (URLComponents) -> URL?)
        добавить("FoundationEssentials.URLComponents.user(URLComponents)", "String?", "{ $0.user } as @Sendable (URLComponents) -> String?", { $0.user } as @Sendable (URLComponents) -> String?)
    }
}
