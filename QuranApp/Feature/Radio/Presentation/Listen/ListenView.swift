//
//  ListenView.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 21/12/2026
//

import SwiftUI
import Core
import SDWebImageSwiftUI

// MARK: - ListenView

struct ListenView: View {

    @StateObject private var radioVM: RadioStationsViewModel
    @ObservedObject private var player  = RadioPlayer.shared
    @ObservedObject private var audio   = AudioEngine.library
    @ObservedObject private var offline = OfflineRadioService.shared

    @State private var selectedTab      = 0
    @State private var reciters: [ReciterInfo] = []
    @State private var searchText       = ""
    @State private var searchExpanded   = false
    @State private var reciterFilter    = 0

    private let tabTitles = [
        AppLocalizedKeys.reciters.value,
        AppLocalizedKeys.listenLiveRadios.value,
        AppLocalizedKeys.listenFavorites.value
    ]

    init(coordinator: any RadioCoordinating) {
        _radioVM = StateObject(wrappedValue: RadioStationsViewModel(coordinator: coordinator))
    }

    var body: some View {
        MainView(viewModel: radioVM) {
            VStack(spacing: 0) {
                segmentedControl
                    .padding(.top, 10)
                searchRow
                tabContent
                players
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .customBackground(.background)
            .animation(.easeInOut(duration: 0.2), value: selectedTab)
            .animation(.easeInOut(duration: 0.2), value: searchExpanded)
        }
        .sheet(isPresented: $radioVM.showReciterLibrary) {
            NavigationStack {
                ReciterLibraryView()
                    .environmentObject(AudioEngine.library)
            }
            .presentationDragIndicator(.visible)
        }
        .onAppear {
            radioVM.onAppear()
            loadReciters()
        }
    }
}

// MARK: - Segmented Control

private extension ListenView {

    var segmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(0..<3, id: \.self) { idx in
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) { selectedTab = idx }
                } label: {
                    Text(tabTitles[idx])
                        .font(.system(size: 14, weight: selectedTab == idx ? .semibold : .regular))
                        .foregroundColor(
                            selectedTab == idx
                                ? ColorStyle.primary.color
                                : ColorStyle.onSurfaceVariant.color
                        )
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background {
                            if selectedTab == idx {
                                Capsule()
                                    .fill(Color.cardSurface)
                                    .padding(3)
                            }
                        }
                }
                .buttonStyle(.plain)
            }
        }
        .background(Color.surfaceContainerHigh)
        .clipShape(Capsule())
        .padding(.horizontal, .big)
    }

    var searchRow: some View {
        HStack(spacing: 10) {
            Button {
                withAnimation { searchExpanded.toggle() }
                if !searchExpanded { searchText = "" }
            } label: {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(ColorStyle.onSurfaceVariant.color)
                    .frame(width: 38, height: 38)
                    .background(Circle().fill(Color.surfaceContainerHigh))
            }
            .buttonStyle(.plain)

            if searchExpanded {
                TextField(AppLocalizedKeys.search.value, text: $searchText)
                    .font(.system(size: 15))
                    .customForeground(.onSurface)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 9)
                    .background(RoundedRectangle(cornerRadius: 10).fill(Color.surfaceContainerHigh))
                    .transition(.move(edge: .leading).combined(with: .opacity))
            }
        }
        .padding(.horizontal, .big)
        .padding(.top, 14)
        .padding(.bottom, 6)
    }

    @ViewBuilder
    var tabContent: some View {
        switch selectedTab {
        case 0: recitersTab
        case 1: liveRadiosTab
        default: favoritesTab
        }
    }
}

// MARK: - Reciters Tab

private extension ListenView {

    var recitersTab: some View {
        NoIndicatorsScrollView {
            VStack(alignment: .leading, spacing: 0) {
                filterChips
                    .padding(.bottom, 12)

                if !filteredReciters.isEmpty {
                    Text("\(filteredReciters.count) \(AppLocalizedKeys.listenRecitersCount.value)")
                        .customStyle(.caption1, .subtitle)
                        .padding(.horizontal, .big)
                        .padding(.bottom, 8)
                }

                reciterGroupedList
            }
            .padding(.bottom, 32)
        }
    }

    var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                filterChip(AppLocalizedKeys.listenFilterAll.value, index: 0)
                filterChip(AppLocalizedKeys.listenFilterRecent.value, index: 1)
                filterChip(AppLocalizedKeys.listenFilterDownloaded.value, index: 2)
            }
            .padding(.horizontal, .big)
        }
        .padding(.top, 4)
    }

    func filterChip(_ title: String, index: Int) -> some View {
        Button {
            withAnimation(.easeInOut(duration: 0.15)) { reciterFilter = index }
        } label: {
            Text(title)
                .font(.system(size: 13, weight: reciterFilter == index ? .semibold : .regular))
                .foregroundColor(
                    reciterFilter == index
                        ? (index == 0 ? Color.black : ColorStyle.primary.color)
                        : ColorStyle.onSurfaceVariant.color
                )
                .padding(.horizontal, 14)
                .padding(.vertical, 7)
                .background {
                    if reciterFilter == index {
                        Capsule().fill(index == 0 ? ColorStyle.primary.color : ColorStyle.primary.color.opacity(0.15))
                    } else {
                        Capsule().fill(Color.surfaceContainerHigh)
                    }
                }
        }
        .buttonStyle(.plain)
    }

    var filteredReciters: [ReciterInfo] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        var list = reciters
        if reciterFilter == 2 {
            let downloadedSlugs = Set(offline.stations.map { $0.reciterSlug })
            list = list.filter { downloadedSlugs.contains($0.id) }
        }
        guard !query.isEmpty else { return list }
        return list.filter {
            $0.arabicName.localizedCaseInsensitiveContains(query)
            || $0.englishName.localizedCaseInsensitiveContains(query)
        }
    }

    var reciterGroupedList: some View {
        LazyVStack(spacing: 0) {
            ForEach(Array(filteredReciters.enumerated()), id: \.element.id) { idx, reciter in
                reciterRow(reciter, isLast: idx == filteredReciters.count - 1)
            }
        }
        .background(Color.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(ColorStyle.cardBorder.color, lineWidth: 1))
        .padding(.horizontal, .big)
    }

    func reciterRow(_ reciter: ReciterInfo, isLast: Bool) -> some View {
        VStack(spacing: 0) {
            Button {
                radioVM.coordinator?.coordinateToReciterSurahs(reciter: reciter)
            } label: {
                HStack(spacing: 12) {
                    reciterAvatar(reciter)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(reciter.englishName)
                            .customStyle(.bodyMedium, .onSurface)
                            .lineLimit(1)
                        Text(narrationLabel(for: reciter))
                            .customStyle(.caption1, .subtitle)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 8)
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14))
                        .foregroundColor(ColorStyle.subtitle.color)
                        .frame(width: 32, height: 32)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)

            if !isLast {
                Divider()
                    .padding(.leading, 68)
            }
        }
    }

    func reciterAvatar(_ reciter: ReciterInfo) -> some View {
        Group {
            if let urlString = reciter.imageURL, let url = URL(string: urlString) {
                WebImage(url: url) { img in img.resizable().scaledToFill() }
                    placeholder: {
                        initialsCircle(for: reciter)
                    }
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
            } else {
                initialsCircle(for: reciter)
            }
        }
    }

    func initialsCircle(for reciter: ReciterInfo) -> some View {
        Circle()
            .fill(avatarColor(for: reciter))
            .frame(width: 44, height: 44)
            .overlay(
                Text(initials(from: reciter.englishName))
                    .font(.system(size: 15, weight: .bold))
                    .foregroundColor(.white)
            )
    }

    func avatarColor(for reciter: ReciterInfo) -> Color {
        let colors: [Color] = [
            Color(red: 0.18, green: 0.55, blue: 0.34),
            Color(red: 0.22, green: 0.40, blue: 0.65),
            Color(red: 0.45, green: 0.25, blue: 0.60),
            Color(red: 0.70, green: 0.35, blue: 0.15),
            Color(red: 0.60, green: 0.15, blue: 0.30),
            Color(red: 0.15, green: 0.50, blue: 0.55),
        ]
        return colors[abs(reciter.id.hashValue) % colors.count]
    }

    func initials(from name: String) -> String {
        name.split(separator: " ")
            .prefix(2)
            .compactMap { $0.first.map(String.init) }
            .joined()
            .uppercased()
    }

    func narrationLabel(for reciter: ReciterInfo) -> String {
        let id = reciter.id.lowercased()
        let riwaya: String
        if id.contains("warsh") { riwaya = "Warsh from Nafi" }
        else if id.contains("qaloon") || id.contains("qalon") { riwaya = "Qaloon from Nafi" }
        else { riwaya = "Hafs from Asim" }
        let style = id.contains("mujawwad") ? "Mujawwad" : "Murattal"
        return "\(riwaya) · \(style)"
    }

    func loadReciters() {
        reciters = ReciterLibrary.all
        Task {
            let fresh = await ReciterLibrary.refreshFromRemote()
            if !fresh.isEmpty {
                await MainActor.run { reciters = fresh }
            }
        }
    }
}

// MARK: - Live Radios Tab

private extension ListenView {

    var liveRadiosTab: some View {
        NoIndicatorsScrollView {
            VStack(spacing: 0) {
                if radioVM.isLoadingCatalog {
                    radioSkeletonList
                } else if radioVM.catalogFailed, !radioVM.hasAnyContent {
                    radioErrorView
                } else {
                    radioContent
                }
            }
            .padding(.bottom, 32)
        }
    }

    var radioContent: some View {
        VStack(spacing: 0) {
            if !radioVM.liveStations.isEmpty {
                radioSectionHeader(
                    AppLocalizedKeys.radioSectionLive.value,
                    hint: nil,
                    count: radioVM.liveStations.count
                )
                radioGroupedCard {
                    ForEach(Array(radioVM.liveStations.enumerated()), id: \.element.id) { idx, station in
                        radioGroupRow(
                            title: radioVM.name(for: station),
                            detail: nil,
                            isLast: idx == radioVM.liveStations.count - 1,
                            isCurrent: radioVM.isCurrent(station),
                            isPlaying: radioVM.isCurrent(station) && player.isPlaying,
                            isLoading: radioVM.isCurrent(station) && player.isLoading,
                            isEnabled: radioVM.isOnline
                        ) { radioVM.openLiveChannel(station) }
                    }
                }
                .padding(.bottom, 28)
            }

            if !radioVM.audioStations.isEmpty {
                radioSectionHeader(
                    AppLocalizedKeys.radioSectionStations.value,
                    hint: nil,
                    count: radioVM.audioStations.count
                )
                radioGroupedCard {
                    ForEach(Array(radioVM.audioStations.enumerated()), id: \.element.id) { idx, station in
                        radioGroupRow(
                            title: radioVM.name(for: station),
                            detail: nil,
                            isLast: idx == radioVM.audioStations.count - 1,
                            isCurrent: radioVM.isCurrent(station),
                            isPlaying: radioVM.isCurrent(station) && player.isPlaying,
                            isLoading: radioVM.isCurrent(station) && player.isLoading,
                            isEnabled: radioVM.isOnline
                        ) { radioVM.play(station) }
                    }
                }
            }
        }
    }

    func radioSectionHeader(_ title: String, hint: String?, count: Int) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .customStyle(.heading3, .onSurface)
                if let hint {
                    Text(hint)
                        .customStyle(.caption1, .subtitle)
                }
            }
            Spacer()
            Text("\(count) \(AppLocalizedKeys.listenStationsCount.value)")
                .customStyle(.caption1, .subtitle)
        }
        .padding(.horizontal, .big)
        .padding(.bottom, 10)
        .padding(.top, 4)
    }

    func radioGroupedCard<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(Color.cardSurface)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(ColorStyle.cardBorder.color, lineWidth: 1))
        .padding(.horizontal, .big)
        .padding(.bottom, 8)
    }

    func radioGroupRow(
        title: String,
        detail: String?,
        isLast: Bool,
        isCurrent: Bool,
        isPlaying: Bool,
        isLoading: Bool,
        isEnabled: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 0) {
            Button { onTap() } label: {
                HStack(spacing: 12) {
                    radioStationIcon(isCurrent: isCurrent, isPlaying: isPlaying)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(title)
                            .customStyle(.bodyMedium, .onSurface)
                            .lineLimit(1)
                        if let detail, !detail.isEmpty {
                            Text(detail)
                                .customStyle(.caption1, .subtitle)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 8)
                    if isLoading {
                        ProgressView().scaleEffect(0.75)
                    } else {
                        Image(systemName: "ellipsis")
                            .font(.system(size: 14))
                            .foregroundColor(ColorStyle.subtitle.color)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 13)
            }
            .buttonStyle(.plain)
            .disabled(!isEnabled)
            .opacity(isEnabled ? 1 : 0.5)

            if !isLast {
                Divider().padding(.leading, 68)
            }
        }
    }

    func radioStationIcon(isCurrent: Bool, isPlaying: Bool) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 10)
                .fill(isCurrent
                    ? ColorStyle.primary.color
                    : ColorStyle.primary.color.opacity(0.15))
                .frame(width: 44, height: 44)
            Image(systemName: "dot.radiowaves.left.and.right")
                .font(.system(size: 17, weight: .medium))
                .foregroundColor(isCurrent ? .white : ColorStyle.primary.color)
                .symbolEffect(.variableColor.iterative, isActive: isPlaying)
        }
    }

    var radioSkeletonList: some View {
        VStack(spacing: 10) {
            ForEach(0..<6, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 14)
                    .customFill(.container)
                    .frame(height: 68)
                    .withShimmerOverlay(cornerRadius: 14)
            }
        }
        .padding(.horizontal, .big)
        .padding(.top, 16)
    }

    var radioErrorView: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "wifi.exclamationmark")
                .font(.system(size: 48))
                .customForeground(.subtitle)
            Text(radioVM.offlineBanner)
                .customStyle(.bodySmall, .subtitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button { radioVM.retry() } label: {
                Text(radioVM.retryTitle)
                    .customStyle(.subheadline, .onPrimary)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(RoundedRectangle(cornerRadius: 10).customFill(.primary))
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .frame(maxWidth: .infinity, minHeight: 300)
    }
}

// MARK: - Favorites Tab

private extension ListenView {

    var favoritesTab: some View {
        VStack(spacing: 20) {
            Spacer()
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.surfaceContainerHigh)
                .frame(width: 80, height: 80)
                .overlay(
                    Image(systemName: "star.fill")
                        .font(.system(size: 32))
                        .foregroundColor(.yellow)
                )

            Text(AppLocalizedKeys.listenNoFavorites.value)
                .customStyle(.heading3, .onSurface)

            Text(AppLocalizedKeys.listenNoFavoritesHint.value)
                .customStyle(.bodySmall, .subtitle)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Button {
                withAnimation(.easeInOut(duration: 0.2)) { selectedTab = 0 }
            } label: {
                Text(AppLocalizedKeys.listenBrowseReciters.value)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(Color.black)
                    .padding(.horizontal, 32)
                    .padding(.vertical, 14)
                    .background(Capsule().fill(ColorStyle.primary.color))
            }
            .buttonStyle(.plain)
            .padding(.top, 4)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Players

private extension ListenView {

    @ViewBuilder
    var players: some View {
        if radioVM.isPlayerVisible {
            RadioMiniPlayer(
                title: radioVM.playerTitle,
                subtitle: radioVM.playerSubtitle,
                isPlaying: radioVM.isPlayerPlaying,
                isLoading: radioVM.isPlayerLoading,
                toggleLabel: radioVM.playerToggleLabel,
                stopLabel: radioVM.playerStopLabel,
                onToggle: radioVM.toggleCurrent,
                onStop: radioVM.stopCurrent
            )
            .transition(.move(edge: .bottom).combined(with: .opacity))
        }
        if audio.hasActiveVerse {
            RecitationsPlayerBar()
                .environmentObject(AudioEngine.library)
                .transition(.move(edge: .bottom).combined(with: .opacity))
        }
    }
}
