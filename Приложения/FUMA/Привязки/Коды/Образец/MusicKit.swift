// @generated фум-привязки | Правьте входы или Инструменты/генератор-привязок.
import Foundation
import MusicKit
import SwiftUI

@MainActor func примерMusicKit(_ значения: inout [String: String]) {
    значения["MusicKit.MusicAuthorization.Status.init(rawValue:String)"] = String(MusicAuthorization.Status.authorized.rawValue as String)
    значения["MusicKit.MusicItemID.init(rawValue:String)"] = подобрать { (n: String) -> String? in MusicItemID(rawValue: n).rawValue }
    значения["MusicKit.MusicLibrary.Error.init(rawValue:String)"] = String(MusicLibrary.Error.addToPlaylistFailed.rawValue as String)
    значения["MusicKit.MusicSubscription.Error.init(rawValue:String)"] = String(MusicSubscription.Error.permissionDenied.rawValue as String)
    значения["MusicKit.MusicSubscriptionOffer.Action.init(rawValue:String)"] = String(MusicSubscriptionOffer.Action.subscribe.rawValue as String)
    значения["MusicKit.MusicSubscriptionOffer.MessageIdentifier.init(rawValue:String)"] = String(MusicSubscriptionOffer.MessageIdentifier.addMusic.rawValue as String)
    значения["MusicKit.MusicTokenRequestError.init(rawValue:String)"] = String(MusicTokenRequestError.developerTokenRequestFailed.rawValue as String)
    значения["MusicKit.MusicTokenRequestOptions.init(rawValue:Int)"] = String(MusicTokenRequestOptions.ignoreCache.rawValue as Int)
}
