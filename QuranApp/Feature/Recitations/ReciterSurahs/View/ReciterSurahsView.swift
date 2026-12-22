//
//  ReciterSurahsView.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 12/10/2026
//

import SwiftUI
import Core
import SDWebImageSwiftUI

// MARK: - ReciterSurahsView

struct ReciterSurahsView: View {

    @StateObject private var viewModel: ReciterSurahsViewModel
    @ObservedObject private var audio = AudioEngine.library

    init(coordinator: any RecitationsCoordinating, reciter: ReciterInfo) {
        _viewModel = StateObject(
            wrappedValue: ReciterSurahsViewModel(coordinator: coordinator, reciter: reciter)
        )
    }

    var body: some View {
        MainView(viewModel: viewModel) {
            mainContent
        }
    }
}

// MARK: - Layout

private extension ReciterSurahsView {

    var mainContent: some View {
        VStack(spacing: 0) {
            navigationBar
            NoIndicatorsScrollView {
                VStack(spacing: 0) {
                    reciterInfoSection
                        .padding(.horizontal, .big)
                        .padding(.top, .sm)
                        .padding(.bottom, 20)

                    if !viewModel.reciter.radioIds.isEmpty {
                        reciterRadioCard
                            .padding(.horizontal, .big)
                            .padding(.bottom, 16)
                    }

                    searchBar
                        .padding(.horizontal, .big)
                        .padding(.bottom, 16)

                    if viewModel.downloadedCount > 0 {
                        filterTabs
                            .padding(.horizontal, .big)
                            .padding(.bottom, 16)
                    }

                    surahsSection
                        .padding(.horizontal, .big)
                        .padding(.bottom, 32)
                }
            }
            if audio.hasActiveVerse {
                RecitationsPlayerBar()
                    .environmentObject(AudioEngine.library)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .customBackground(.background)
        .animation(.easeInOut(duration: 0.22), value: audio.hasActiveVerse)
        .onChange(of: viewModel.downloadedCount) { _, count in
            if count == 0 { viewModel.showDownloadedOnly = false }
        }
    }

    // MARK: - Navigation Bar

    var navigationBar: some View {
        HStack {
            Button(action: viewModel.onBackTapped) {
                Image(systemName: "chevron.backward")
                    .font(.system(size: 15, weight: .semibold))
                    .customForeground(.subtitle)
                    .frame(width: 38, height: 38)
                    .background(Circle().customFill(.container))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocalizedKeys.back.value)

            Spacer()

            Button {} label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 15, weight: .semibold))
                    .customForeground(.subtitle)
                    .frame(width: 38, height: 38)
                    .background(Circle().customFill(.container))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, .big)
        .padding(.vertical, .sm)
    }

    // MARK: - Reciter Info

    var reciterInfoSection: some View {
        HStack(alignment: .top, spacing: 14) {
            reciterAvatar

            VStack(alignment: .leading, spacing: 8) {
                Text(viewModel.reciterName)
                    .customStyle(.kitab(size: 20, bold: true), .onSurface)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    Text(viewModel.recitationStyle)
                        .customStyle(.caption1, .onSurface)
                        .lineLimit(1)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .background(Capsule().customFill(.container))

                    Button {} label: {
                        Image(systemName: "star")
                            .font(.system(size: 13, weight: .medium))
                            .customForeground(.subtitle)
                            .frame(width: 32, height: 32)
                            .background(Circle().customFill(.container))
                    }
                    .buttonStyle(.plain)
                }

                Text(viewModel.surahCountText)
                    .customStyle(.caption2, .subtitle)
            }

            Spacer(minLength: 0)
        }
    }

    var reciterAvatar: some View {
        WebImage(url: URL(string: viewModel.reciter.imageURL ?? "")) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            RoundedRectangle(cornerRadius: 14)
                .customFill(.surfaceContainerHigh)
                .overlay(
                    Image(systemName: "person.fill")
                        .font(.system(size: 24))
                        .customForeground(.onSurfaceVariant)
                )
        }
        .frame(width: 80, height: 80)
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Radio Card

    var reciterRadioCard: some View {
        HStack(spacing: 14) {
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white.opacity(0.9))

            VStack(alignment: .leading, spacing: 2) {
                Text("Reciter radio")
                    .customStyle(.kitab(size: 15, bold: true), .onPrimary)
                Text("online")
                    .customStyle(.caption1, .onPrimary)
                    .opacity(0.75)
            }

            Spacer(minLength: 0)

            Button {} label: {
                Image(systemName: "play.fill")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(ColorStyle.primary.color)
                    .frame(width: 46, height: 46)
                    .background(Circle().fill(Color.white))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(ColorStyle.primary.color)
        )
    }

    // MARK: - Search Bar

    var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15))
                .customForeground(.onSurfaceVariant)

            TextField(AppLocalizedKeys.searchSurahOrAyah.value, text: $viewModel.searchText)
                .customForeground(.onSurface)
                .submitLabel(.search)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Capsule().customFill(.container))
    }

    // MARK: - Filter Tabs

    var filterTabs: some View {
        HStack(spacing: 0) {
            filterTab(
                title: "All \(viewModel.surahs.count)",
                isSelected: !viewModel.showDownloadedOnly,
                action: { viewModel.showDownloadedOnly = false }
            )
            filterTab(
                title: "Downloaded \(viewModel.downloadedCount)",
                isSelected: viewModel.showDownloadedOnly,
                action: { viewModel.showDownloadedOnly = true }
            )
        }
        .padding(4)
        .background(Capsule().customFill(.container))
    }

    func filterTab(title: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .customStyle(.kitab(size: 14, bold: isSelected), isSelected ? .primary : .subtitle)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 9)
                .background(
                    Capsule()
                        .fill(isSelected ? ColorStyle.surfaceContainerHigh.color : Color.clear)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Surahs Section

    var surahsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader
            surahListContainer
        }
    }

    var sectionHeader: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 2) {
                Text(AppLocalizedKeys.surahs.value)
                    .customStyle(.kitab(size: 18, bold: true), .onSurface)
                Text(viewModel.surahCountText)
                    .customStyle(.caption2, .subtitle)
            }

            Spacer()

            if viewModel.isDownloadingAll {
                Button(action: viewModel.cancelDownload) {
                    SurahDownloadingRing(size: 22)
                }
                .buttonStyle(.plain)
            } else {
                Button(action: viewModel.onDownloadAllTapped) {
                    Image(systemName: "icloud.and.arrow.down")
                        .font(.system(size: 20, weight: .semibold))
                        .customForeground(.primary)
                }
                .buttonStyle(.plain)
            }
        }
    }

    var surahListContainer: some View {
        VStack(spacing: 0) {
            let list = viewModel.filteredSurahs
            ForEach(Array(list.enumerated()), id: \.element.id) { idx, surah in
                Button {
                    viewModel.onSurahTapped(surah)
                } label: {
                    ReciterSurahRowView(
                        surah: surah,
                        isActive: viewModel.isActive(surah),
                        isPlaying: audio.isPlaying,
                        isDownloaded: viewModel.isDownloaded(surah),
                        isDownloading: viewModel.isDownloading(surah),
                        versesText: viewModel.versesText(for: surah),
                        originText: viewModel.originText(for: surah),
                        onDownload: { viewModel.downloadSurah(surah) },
                        onCancelDownload: { viewModel.cancelDownload() },
                        onDeleteDownload: { viewModel.deleteDownload(surah) },
                        onPlayNext: { viewModel.playNext(surah) },
                        onAddToFavourites: {}
                    )
                }
                .buttonStyle(.plain)

                if idx < list.count - 1 {
                    Divider()
                        .padding(.leading, 54)
                }
            }
        }
        .background(Color.cardSurface)
        .customCornerRadius(16)
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(ColorStyle.cardBorder.color, lineWidth: 1)
        )
    }
}
