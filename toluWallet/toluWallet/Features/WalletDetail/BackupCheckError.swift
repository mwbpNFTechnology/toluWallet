//
//  BackupCheckError.swift
//  toluWallet
//
//  Why asking the tag about a wallet's backup didn't give an answer.
//

import Foundation

enum BackupCheckError: LocalizedError {
    case invalidSlots
    case notReady
    case wrongTag
    case unknownOrigin

    var errorDescription: String? {
        switch self {
        case .invalidSlots:
            return "This wallet's object ids can't be read."
        case .notReady:
            return "The check couldn't start. Try again."
        case .wrongTag:
            return "This tag holds a different key. Tap the tag this wallet was created on."
        case .unknownOrigin:
            return "The tag didn't say where this key came from, so its backup stays unknown."
        }
    }
}
