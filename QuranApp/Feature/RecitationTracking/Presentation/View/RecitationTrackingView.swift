//
//  RecitationTrackingView.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 07/12/2026.
//

import SwiftUI
import Core
import TajweedFormer

struct RecitationTrackingView: View {

    @StateObject private var viewModel: RecitationTrackingViewModel
    @Environment(\.dismiss) private var dismiss
    @State private var isSharingSettingsPresented = false

    private let sharingTheme = SharingTheme(accent: ColorStyle.primary.color, cornerRadius: 16)

    init(surahNumber: Int, startAyah: Int) {
        _viewModel = StateObject(wrappedValue: RecitationTrackingViewModel(surahNumber: surahNumber, startAyah: startAyah))
    }

    var body: some View {
        VStack(spacing: 0) {
            topBar
            ayahList
        }
        .background(Color.mushafPage.ignoresSafeArea())
        .background {
            if let client = viewModel.client {
                Color.clear
                    .quranLabSharing(client, theme: sharingTheme)
            }
        }
        .sheet(isPresented: $isSharingSettingsPresented) {
            if let client = viewModel.client {
                SharingSettingsView(client, theme: sharingTheme)
            }
        }
        .appDirection()
        .onAppear { viewModel.onAppear() }
        .onDisappear { viewModel.onDisappear() }
    }

    // MARK: - Top Bar

    private var topBar: some View {
        HStack(spacing: 8) {
            circleButton(systemName: "xmark", accessibilityLabel: viewModel.closeTitle) {
                dismiss()
            }
            Spacer(minLength: 0)
            VStack(spacing: 2) {
                Text(viewModel.surahTitle)
                    .font(.headline)
                    .customForeground(.onSurface)
                Text(viewModel.screenTitle)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .lineLimit(1)
            Spacer(minLength: 0)
            if viewModel.client != nil {
                circleButton(systemName: "gearshape", accessibilityLabel: viewModel.sharingSettingsTitle) {
                    isSharingSettingsPresented = true
                }
            } else {
                Color.clear
                    .frame(width: 44, height: 44)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 4)
    }

    private func circleButton(systemName: String, accessibilityLabel: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.secondary)
                .frame(width: 32, height: 32)
                .background(Circle().fill(Color.secondary.opacity(0.12)))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }

    // MARK: - Ayah List

    private var ayahList: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 20) {
                    ForEach(viewModel.ayahs) { ayah in
                        RecitationAyahCard(
                            ayah: ayah,
                            wordStates: viewModel.wordStates(for: ayah),
                            isSelectable: viewModel.canSelectAyah,
                            selectionHint: viewModel.verseSelectionHint,
                            onSelect: { viewModel.selectAyah(ayah.ayah) }
                        )
                        .id(ayah.ayah)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 20)
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                RecitationControlBar(
                    phase: viewModel.phase,
                    headlineText: viewModel.headlineText,
                    statusText: viewModel.statusText,
                    actionTitle: viewModel.actionTitle,
                    micAccessibilityLabel: viewModel.micAccessibilityLabel,
                    onToggleListening: viewModel.toggleListening,
                    onAction: viewModel.performAction
                )
            }
            .onAppear {
                proxy.scrollTo(viewModel.startAyah, anchor: .top)
            }
            .onChange(of: viewModel.position?.ayah) { _, ayah in
                guard let ayah else { return }
                withAnimation(.easeInOut(duration: 0.3)) {
                    proxy.scrollTo(ayah, anchor: .top)
                }
            }
        }
    }
}
