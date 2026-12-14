//
//  WalletBackup.swift
//  toluWallet
//
//  Whether anything outside the tag can bring a wallet back.
//

import Foundation

enum WalletBackup: String, Codable, Sendable {
    /// The tag generated the key. Nothing can restore it.
    case noBackup = "none"
    /// A seed phrase was shown when the wallet was made — on this phone or on
    /// a cold device — and is, one hopes, on paper somewhere.
    case seedPhrase
    /// The tag says the key was written onto it, not made there (a wallet
    /// added as "already on the tag", or checked later): a copy existed
    /// outside the tag once — its seed phrase, if a phone or a cold device
    /// made it.
    case imported

    /// What the tag's Origin attribute for the key says: made inside it, or
    /// written onto it. `nil` for anything else.
    init?(tagOrigin: UInt8) {
        switch tagOrigin {
        case 0x02: self = .noBackup
        case 0x01: self = .imported
        default: return nil
        }
    }

    var summary: String {
        switch self {
        case .noBackup: "none · key made in the tag"
        case .seedPhrase: "seed phrase · on paper"
        case .imported: "written to the tag · its seed phrase"
        }
    }
}
