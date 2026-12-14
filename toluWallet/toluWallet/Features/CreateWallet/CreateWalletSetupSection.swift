//
//  CreateWalletSetupSection.swift
//  toluWallet
//
//  Stage one of creating a wallet: the label, the tag slots, and where the
//  key comes from.
//

import SwiftUI

struct CreateWalletSetupSection: View {
    @Bindable var model: CreateWalletViewModel

    private let accent = Tolu.Palette.lime

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            ToluHeading(text: "name it, pick a slot,\nthen tap the tag", accent: accent)
                .padding(.bottom, 2)

            WalletSetupFields(
                label: $model.label,
                keyObjectID: $model.keyObjectIdText,
                phoneKeyObjectID: $model.phoneKeyObjectIdText,
                slotsCollide: model.slotsCollide,
                slotsLocked: model.hasWrittenToTag,
                accent: accent
            )

            VStack(alignment: .leading, spacing: 10) {
                SectionHeader(title: "where the key comes from")
                ForEach(KeyOrigin.allCases) { origin in
                    ChoiceCard(title: origin.title, detail: origin.detail,
                               isSelected: model.origin == origin, accent: accent) {
                        model.origin = origin
                    }
                }
            }
            .disabled(model.hasWrittenToTag)
            .opacity(model.hasWrittenToTag ? 0.5 : 1)

            notice

            if let error = model.setupError {
                Text(error)
                    .toluFont(12)
                    .foregroundStyle(Tolu.Palette.coral)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !model.isNfcAvailable {
                Text("nfc isn't available here — run on a real iphone.")
                    .toluFont(12)
                    .foregroundStyle(Tolu.Palette.amber)
            }
        }
        .onChange(of: model.keyObjectIdText) { model.keySlotChanged() }
        .onChange(of: model.phoneKeyObjectIdText) { model.phoneKeySlotChanged() }
    }

    /// What is worth knowing about the chosen way before going on.
    @ViewBuilder
    private var notice: some View {
        if model.hasWrittenToTag {
            NoticeCard(
                systemImage: "lock",
                text: "The key may already be on the tag, where it can't be removed. Only the label can change now — continue to finish this wallet."
            )
        } else {
            originNotice
        }
    }

    @ViewBuilder
    private var originNotice: some View {
        switch model.origin {
        case .tag:
            NoticeCard(
                systemImage: "exclamationmark.triangle",
                text: "The key is generated inside the tag and can't be exported or backed up, and only this iPhone can sign with it. If the tag is lost, or this iPhone is lost or erased, whatever this wallet holds is gone. A new iPhone can't sign for it either, even one restored from this iPhone's backup or set up from it with Quick Start. Keep small amounts here, or choose a seed phrase."
            )
            Toggle(isOn: $model.acknowledgesNoBackup) {
                Text("I understand this wallet has no backup")
                    .toluFont(13, weight: .medium)
                    .foregroundStyle(Tolu.Palette.text)
            }
            .tint(accent)
            .padding(.horizontal, 4)
        case .seedPhrase:
            NoticeCard(
                systemImage: "pencil.and.list.clipboard",
                text: "Have pen and paper ready, somewhere private. This phone makes the 12 words and holds their key for a moment before it goes onto the tag. For a key that never touches a phone, create the wallet with a cold device instead."
            )
        case .existing:
            EmptyView()
        }
    }
}

#Preview {
    ScrollView {
        CreateWalletSetupSection(model: CreateWalletViewModel(store: WalletStore()))
            .padding()
    }
    .background(Tolu.Palette.ink)
}
