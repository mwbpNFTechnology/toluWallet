//
//  BackupCheckCard.swift
//  toluWallet
//
//  Shown under "on the tag" while a wallet's backup is unknown: what the
//  check finds out, and the tap that runs it. Gone once the answer is saved.
//

import SwiftUI

struct BackupCheckCard: View {
    let wallet: WalletRecord

    @Environment(WalletStore.self) private var store
    @State private var model = BackupCheckModel()

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            NoticeCard(
                systemImage: "questionmark.circle",
                text: "This wallet was saved before toluWallet kept track of backups. One tap asks the tag whether its key was made there, so nothing can bring it back, or written onto it from a seed phrase."
            )
            PrimaryButton("Check on the tag", systemImage: "wave.3.forward",
                          isEnabled: !model.running, isLoading: model.running) {
                Task { await model.check(wallet, store: store) }
            }
            if let errorText = model.errorText {
                Text(errorText)
                    .toluFont(12)
                    .foregroundStyle(Tolu.Palette.coral)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

#Preview {
    BackupCheckCard(wallet: .preview)
        .environment(WalletStore())
        .padding()
        .background(Tolu.Palette.ink)
}
