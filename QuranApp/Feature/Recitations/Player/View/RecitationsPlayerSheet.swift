//
//  RecitationsPlayerSheet.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 12/10/2026
//

import SwiftUI
import AVKit
import MediaPlayer
import Core
import SDWebImageSwiftUI

// MARK: - RecitationsPlayerSheet

struct RecitationsPlayerSheet: View {

    @EnvironmentObject private var audio: AudioEngine
    @Environment(\.dismiss) private var dismiss

    @State private var showQueue: Bool = false
    @State private var isRepeatSheetPresenting: Bool = false
    @State private var sleepTimerMinutes: Int = 0

    var body: some View {
        NavigationStack {
            ZStack {
                Color.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    if showQueue {
                        queuePanel
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        artworkSection
                    }

                    trackInfoRow
                        .padding(.horizontal, 28)
                        .padding(.top, 20)
                        .padding(.bottom, 12)

                    controlsRow
                        .padding(.horizontal, 28)
                        .padding(.bottom, 16)

                    scrubber
                        .padding(.horizontal, 28)
                        .padding(.bottom, 16)

                    bottomToolbar
                        .padding(.horizontal, 28)
                        .padding(.bottom, 24)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(audio.currentSurahArabicName)
                        .customStyle(.kitab(size: 16, bold: true), .onSurface)
                }
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 16, weight: .medium))
                            .customForeground(.onSurface)
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .customSheet(isPresented: $isRepeatSheetPresenting, fraction: 1.0, detents: [.large]) {
            RepeatSettingsSheet()
                .presentationDragIndicator(.visible)
        }
    }
}

// MARK: - Artwork Section

private extension RecitationsPlayerSheet {

    var artworkSection: some View {
        let size = UIScreen.main.bounds.width - 80
        return VStack(spacing: 0) {
            backgroundSoundButton
                .padding(.horizontal, 28)
                .padding(.top, 8)

            Spacer(minLength: 20)

            artworkCard
                .frame(width: size, height: size)
                .shadow(color: ColorStyle.black.color.opacity(0.22), radius: 28, y: 12)

            Spacer(minLength: 20)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    var backgroundSoundButton: some View {
        Button {} label: {
            HStack(spacing: 6) {
                Image(systemName: "chevron.down")
                    .font(.system(size: 11, weight: .semibold))
                    .customForeground(.subtitle)
                Text("Background sound")
                    .customStyle(.caption1, .onSurface)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(Capsule().customFill(.container))
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    var artworkCard: some View {
        WebImage(url: URL(string: audio.currentReciter.imageURL ?? "")) { image in
            image.resizable().scaledToFill()
        } placeholder: {
            Color.surfaceContainerLow
                .overlay(
                    Image(systemName: "waveform")
                        .font(.system(size: 64, weight: .light))
                        .customForeground(.primary)
                )
        }
        .customCornerRadius(24)
        .clipped()
    }
}

// MARK: - Queue Panel

private extension RecitationsPlayerSheet {

    var queuePanel: some View {
        VStack(spacing: 0) {
            HStack {
                Text("Up Next")
                    .customStyle(.kitab(size: 20, bold: true), .onSurface)
                Spacer()
                Button {} label: {
                    HStack(spacing: 2) {
                        Text("View all")
                            .customStyle(.caption1, .primary)
                        Image(systemName: "chevron.forward")
                            .font(.system(size: 11, weight: .semibold))
                            .customForeground(.primary)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, .xBig)
            .padding(.top, .md)
            .padding(.bottom, 16)

            ScrollView {
                LazyVStack(spacing: 0) {
                    // Currently playing
                    Text("Currently playing")
                        .customStyle(.caption1, .subtitle)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, .xBig)
                        .padding(.bottom, 8)

                    currentlyPlayingRow
                        .padding(.horizontal, .xBig)
                        .padding(.bottom, 20)

                    // Playing next header
                    HStack {
                        Text("Playing next")
                            .customStyle(.caption1, .subtitle)

                        Spacer()

                        Button {} label: {
                            Image(systemName: "shuffle")
                                .font(.system(size: 15, weight: .medium))
                                .customForeground(.subtitle)
                        }
                        .buttonStyle(.plain)

                        Button(action: audio.cycleRepeatMode) {
                            Image(systemName: audio.repeatMode.icon)
                                .font(.system(size: 15, weight: .medium))
                                .customForeground(audio.repeatMode == .off ? .subtitle : .primary)
                        }
                        .buttonStyle(.plain)
                        .padding(.leading, 12)
                    }
                    .padding(.horizontal, .xBig)
                    .padding(.bottom, 8)

                    ForEach(upcomingSurahs.prefix(15), id: \.surahNumber) { item in
                        queueRow(item: item)
                    }
                }
                .padding(.bottom, 16)
            }
        }
        .frame(maxWidth: .infinity)
    }

    var currentlyPlayingRow: some View {
        HStack(spacing: 12) {
            Image(systemName: "minus.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(.red.opacity(0.7))

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(ColorStyle.primary.color)
                Text("\(audio.currentSurahNumber)")
                    .customStyle(.caption1, .onPrimary)
                    .bold()
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(audio.currentSurahArabicName)
                    .customStyle(.kitab(size: 15, bold: true), .primary)
                    .lineLimit(1)
                Text(audio.currentReciter.arabicName)
                    .customStyle(.caption2, .subtitle)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(ColorStyle.primary.color.opacity(0.12))
        )
    }

    struct QueueItem {
        let surahNumber: Int
        let name: String
    }

    var upcomingSurahs: [QueueItem] {
        let current = audio.currentSurahNumber
        guard current < 114 else { return [] }
        return ((current + 1)...114).map {
            QueueItem(surahNumber: $0, name: ReciterLibrary.surahArabicNames[$0] ?? "\($0)")
        }
    }

    func queueRow(item: QueueItem) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "minus.circle.fill")
                .font(.system(size: 22))
                .foregroundColor(.red.opacity(0.7))

            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(ColorStyle.primary.color.opacity(0.18))
                Text("\(item.surahNumber)")
                    .customStyle(.caption1, .primary)
                    .bold()
            }
            .frame(width: 36, height: 36)

            VStack(alignment: .leading, spacing: 2) {
                Text(item.name)
                    .customStyle(.kitab(size: 15), .onSurface)
                    .lineLimit(1)
                Text(audio.currentReciter.arabicName)
                    .customStyle(.caption2, .subtitle)
                    .lineLimit(1)
            }

            Spacer()

            Image(systemName: "line.3.horizontal")
                .font(.system(size: 14))
                .customForeground(.subtitle)
        }
        .padding(.horizontal, .xBig)
        .padding(.vertical, 10)
        .contentShape(Rectangle())
        .onTapGesture {
            audio.playWholeSurah(surahNumber: item.surahNumber)
        }
    }
}

// MARK: - Track Info Row

private extension RecitationsPlayerSheet {

    var trackInfoRow: some View {
        HStack(spacing: 10) {
            WebImage(url: URL(string: audio.currentReciter.imageURL ?? "")) { image in
                image.resizable().scaledToFill()
            } placeholder: {
                Circle().customFill(.surfaceContainerHigh)
            }
            .frame(width: 44, height: 44)
            .clipShape(Circle())

            VStack(alignment: .leading, spacing: 2) {
                Text(audio.currentSurahArabicName)
                    .customStyle(.kitab(size: 15, bold: true), .onSurface)
                    .lineLimit(1)
                Text(audio.currentReciter.arabicName)
                    .customStyle(.caption1, .primary)
                    .lineLimit(1)
            }

            Spacer()

            Button {} label: {
                Image(systemName: "star")
                    .font(.system(size: 17, weight: .medium))
                    .customForeground(.subtitle)
            }
            .buttonStyle(.plain)

            RecitationsAirPlayButton()
                .frame(width: 28, height: 28)
                .customForeground(.subtitle)
        }
    }
}

// MARK: - Scrubber

private extension RecitationsPlayerSheet {

    var scrubber: some View {
        VStack(spacing: 6) {
            GeometryReader { geo in
                let trackWidth = geo.size.width
                let filled = max(0, trackWidth * CGFloat(audio.verseProgress))

                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(ColorStyle.onSurfaceVariant.color.opacity(0.18))
                        .frame(height: 4)

                    Capsule()
                        .customFill(.primary)
                        .frame(width: filled, height: 4)

                    Circle()
                        .customFill(.primary)
                        .frame(width: 13, height: 13)
                        .offset(x: max(0, filled - 6.5))
                }
                .frame(height: 20)
                .contentShape(Rectangle().inset(by: -10))
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { value in
                            guard trackWidth > 0 else { return }
                            audio.seek(to: min(max(0, value.location.x / trackWidth), 1))
                        }
                )
            }
            .frame(height: 20)

            HStack {
                Text(formatTime(audio.verseElapsed))
                    .customStyle(.caption2, .subtitle)
                Spacer()
                Text("-\(formatTime(max(0, audio.verseDuration - audio.verseElapsed)))")
                    .customStyle(.caption2, .subtitle)
            }
            .environment(\.layoutDirection, .leftToRight)
        }
    }

    func formatTime(_ time: TimeInterval) -> String {
        guard time.isFinite, time >= 0 else { return "0:00" }
        let seconds = Int(time)
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}

// MARK: - Controls

private extension RecitationsPlayerSheet {

    var controlsRow: some View {
        HStack(spacing: 0) {
            Button(action: audio.cycleSpeed) {
                Text(audio.currentSpeedLabel)
                    .customStyle(.caption1, .primary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 7)
                    .background(Capsule().customFill(.container))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocalizedKeys.playbackSpeed.value)

            Spacer()

            Button(action: audio.previousVerse) {
                Image(systemName: "backward.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .customForeground(.onSurface)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocalizedKeys.previousVerse.value)

            Spacer()

            playButton

            Spacer()

            Button(action: audio.nextVerse) {
                Image(systemName: "forward.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .customForeground(.onSurface)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(AppLocalizedKeys.nextVerse.value)

            Spacer()

            Button(action: cycleSleepTimer) {
                Image(systemName: sleepTimerMinutes > 0 ? "moon.zzz.fill" : "moon.zzz")
                    .font(.system(size: 20, weight: .medium))
                    .customForeground(sleepTimerMinutes > 0 ? .primary : .subtitle)
            }
            .buttonStyle(.plain)
        }
        .environment(\.layoutDirection, .leftToRight)
    }

    @ViewBuilder
    var playButton: some View {
        if audio.isLoadingVerse {
            ProgressView()
                .tint(ColorStyle.primary.color)
                .frame(width: 68, height: 68)
        } else {
            Button {
                audio.isPlaying ? audio.pause() : audio.resume()
            } label: {
                Image(systemName: audio.isPlaying ? "pause.fill" : "play.fill")
                    .font(.system(size: 27, weight: .semibold))
                    .customForeground(.onPrimary)
                    .frame(width: 68, height: 68)
                    .background(Circle().customFill(.primary))
            }
            .buttonStyle(.plain)
            .accessibilityLabel(audio.isPlaying ? AppLocalizedKeys.pausePlayer.value : AppLocalizedKeys.play.value)
        }
    }

    func cycleSleepTimer() {
        let steps = [0, 15, 30, 60]
        let idx = steps.firstIndex(of: sleepTimerMinutes) ?? 0
        sleepTimerMinutes = steps[(idx + 1) % steps.count]
    }
}

// MARK: - Bottom Toolbar

private extension RecitationsPlayerSheet {

    var bottomToolbar: some View {
        HStack {
            Button {
                withAnimation(.easeInOut(duration: 0.25)) { showQueue.toggle() }
            } label: {
                Image(systemName: showQueue ? "list.bullet.rectangle.fill" : "list.bullet")
                    .font(.system(size: 20, weight: .medium))
                    .customForeground(showQueue ? .primary : .subtitle)
            }
            .buttonStyle(.plain)

            Spacer()

            Image(systemName: "speaker.wave.2.fill")
                .font(.system(size: 20, weight: .medium))
                .customForeground(.subtitle)

            Spacer()

            Button {} label: {
                Image(systemName: "book.fill")
                    .font(.system(size: 20, weight: .medium))
                    .customForeground(.subtitle)
            }
            .buttonStyle(.plain)

            Spacer()

            Button(action: audio.cycleRepeatMode) {
                Image(systemName: audio.repeatMode.icon)
                    .font(.system(size: 20, weight: .medium))
                    .customForeground(audio.repeatMode == .off ? .subtitle : .primary)
            }
            .buttonStyle(.plain)
        }
        .environment(\.layoutDirection, .leftToRight)
    }
}

// MARK: - AirPlay

private struct RecitationsAirPlayButton: UIViewRepresentable {

    func makeUIView(context: Context) -> AVRoutePickerView {
        let view = AVRoutePickerView()
        view.activeTintColor = UIColor(ColorStyle.primary.color)
        view.tintColor = UIColor(ColorStyle.onSurface.color)
        view.prioritizesVideoDevices = false
        return view
    }

    func updateUIView(_ uiView: AVRoutePickerView, context: Context) {}
}
