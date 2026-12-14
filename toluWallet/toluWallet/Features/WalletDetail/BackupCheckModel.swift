//
//  BackupCheckModel.swift
//  toluWallet
//
//  For a wallet saved before toluWallet recorded its backup: one tap asks
//  the tag where the key came from. Made inside the tag means nothing can
//  bring it back; written onto it means a seed phrase made it.
//

import Foundation

@Observable
final class BackupCheckModel {

    private(set) var running = false
    private(set) var errorText: String?

    @ObservationIgnored private let runner = Se05xNfcRunner()

    func check(_ wallet: WalletRecord, store: WalletStore) async {
        guard !running else { return }
        running = true
        errorText = nil
        defer { running = false }

        do {
            guard let key = ObjectId.parse(wallet.keyObjectID),
                  let slot = ObjectId.parse(wallet.authObjectID) else {
                throw BackupCheckError.invalidSlots
            }
            let unlock = wallet.unlock
            let expectedAddress = wallet.address.lowercased()

            // Face ID before the NFC sheet, so the two prompts never overlap.
            let signer: DeviceKeySigner? = switch unlock {
            case .thisPhone: try await DeviceKey.unlock(reason: "Check this wallet's backup on the tag")
            case .password: nil
            }

            let origin = try await runner.run(alertMessage: "Hold the tag to check this wallet's backup.") { tag in
                switch unlock {
                case .thisPhone:
                    guard let signer else { throw BackupCheckError.notReady }
                    try await tag.openECKeySession(authObjectId: slot.bytes, signer: signer)
                case .password(let password):
                    try await tag.openUserIdSession(userObjectId: slot.bytes, pin: Array(password.utf8))
                }
                // Same slots on another tag would answer for another key.
                let point = try await tag.readPublicKeyPoint(objectId: key.bytes)
                guard EthereumAddress.from(publicKeyPoint: point) == expectedAddress else {
                    throw BackupCheckError.wrongTag
                }
                return try await tag.readOrigin(objectId: key.bytes)
            }

            guard let backup = WalletBackup(tagOrigin: origin) else { throw BackupCheckError.unknownOrigin }
            try store.setBackup(backup, for: wallet.id)
        } catch {
            errorText = NfcErrorText.describe(error)
        }
    }
}
