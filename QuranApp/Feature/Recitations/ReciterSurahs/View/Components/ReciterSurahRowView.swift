//
//  ReciterSurahRowView.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 12/10/2026
//

import SwiftUI
import Core

// MARK: - Downloading Ring

struct SurahDownloadingRing: View {

    var size: CGFloat = 22
    @State private var rotation: Double = 0

    var body: some View {
        ZStack {
            Circle()
                .stroke(ColorStyle.primary.color.opacity(0.25), lineWidth: 1.5)
            Circle()
                .trim(from: 0, to: 0.72)
                .stroke(ColorStyle.primary.color,
                        style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
                .rotationEffect(.degrees(rotation - 90))
            RoundedRectangle(cornerRadius: 1.5)
                .fill(ColorStyle.primary.color)
                .frame(width: size * 0.3, height: size * 0.3)
        }
        .frame(width: size, height: size)
        .onAppear {
            withAnimation(.linear(duration: 0.9).repeatForever(autoreverses: false)) {
                rotation = 360
            }
        }
    }
}

// MARK: - ReciterSurahRowView

struct ReciterSurahRowView: View {

    let surah: SurahInfo
    let isActive: Bool
    let isPlaying: Bool
    let isDownloaded: Bool
    let isDownloading: Bool
    let versesText: String
    let originText: String
    var isAvailable: Bool = true
    var onDownload: () -> Void = {}
    var onCancelDownload: () -> Void = {}
    var onDeleteDownload: () -> Void = {}
    var onPlayNext: () -> Void = {}
    var onAddToFavourites: () -> Void = {}

    var body: some View {
        HStack(spacing: 12) {
            numberOrMusicIcon
            surahTitles
            Spacer(minLength: 8)
            if isAvailable { trailingActions }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(isActive ? ColorStyle.primary.color.opacity(0.12) : Color.clear)
        .contentShape(Rectangle())
    }

    // MARK: - Number / Music Icon

    @ViewBuilder
    private var numberOrMusicIcon: some View {
        if isActive {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(ColorStyle.primary.color.opacity(0.18))
                Image(systemName: "waveform")
                    .font(.system(size: 14, weight: .semibold))
                    .customForeground(.primary)
                    .symbolEffect(.variableColor.iterative.reversing, value: isPlaying)
            }
            .frame(width: 38, height: 38)
        } else {
            Text("\(surah.id)")
                .customStyle(.caption1, .onSurfaceVariant)
                .frame(width: 30, alignment: .center)
                .opacity(isAvailable ? 1 : 0.4)
        }
    }

    // MARK: - Titles

    private var surahTitles: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(surah.arabicTitle)
                .customStyle(.kitab(size: 16, bold: true), isActive ? .primary : (isAvailable ? .onSurface : .subtitle))
                .lineLimit(1)

            Text(isAvailable ? "\(versesText) · \(originText)" : "Not available in this rewaya")
                .customStyle(.caption2, .subtitle)
                .lineLimit(1)
        }
    }

    // MARK: - Trailing

    @ViewBuilder
    private var trailingActions: some View {
        HStack(spacing: 10) {
            downloadStateButton

            Menu {
                Button { onPlayNext() } label: {
                    Label("Play next", systemImage: "text.line.last.and.arrowhead.forward")
                }
                Button { onAddToFavourites() } label: {
                    Label("Add to favourites", systemImage: "star")
                }
                if isDownloaded {
                    Button(role: .destructive) { onDeleteDownload() } label: {
                        Label("Delete download", systemImage: "trash")
                    }
                } else if !isDownloading {
                    Button { onDownload() } label: {
                        Label("Download", systemImage: "icloud.and.arrow.down")
                    }
                }
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 12, weight: .semibold))
                    .customForeground(.subtitle)
                    .frame(width: 26, height: 26)
                    .background(Circle().customFill(.container))
            }
        }
    }

    @ViewBuilder
    private var downloadStateButton: some View {
        if isDownloading {
            Button(action: onCancelDownload) {
                SurahDownloadingRing(size: 22)
            }
            .buttonStyle(.plain)
        } else if isDownloaded {
            Image(systemName: "checkmark.icloud.fill")
                .font(.system(size: 18))
                .customForeground(.primary)
        } else {
            Button(action: onDownload) {
                Image(systemName: "icloud.and.arrow.down")
                    .font(.system(size: 17))
                    .customForeground(.subtitle)
            }
            .buttonStyle(.plain)
        }
    }
}
