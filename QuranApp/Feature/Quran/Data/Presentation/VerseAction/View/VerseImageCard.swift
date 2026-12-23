//
//  VerseImageCard.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 16/11/2026.
//

import SwiftUI
import Core

struct VerseImageCardContent {

    let surahName: String
    let verseText: String
    let verseEndGlyph: String?
    let brandName: String
    let layoutDirection: LayoutDirection
}

struct VerseImageCard: View {

    let content: VerseImageCardContent

    static let imageWidth: CGFloat = 390
    static let renderScale: CGFloat = 3

    private static let cardPadding: CGFloat = 24
    private static let ornamentColor = Color(red: 0.60, green: 0.44, blue: 0.26)
    private static let cardBackground = Color(red: 0.98, green: 0.96, blue: 0.92)

    private var verseLine: String {
        guard let glyph = content.verseEndGlyph else { return content.verseText }
        return "\(content.verseText) \(glyph)"
    }

    private var verseFontSize: CGFloat {
        switch content.verseText.count {
        case ..<100:  return 32
        case ..<250:  return 27
        case ..<500:  return 23
        case ..<700:  return 19
        default:      return 16
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            surahBanner
                .padding(.top, 32)
                .padding(.horizontal, Self.cardPadding)

            Text(verseLine)
                .customStyle(.quranPage(size: verseFontSize), .onSurface)
                .multilineTextAlignment(.center)
                .lineSpacing(verseFontSize * 0.55)
                .fixedSize(horizontal: false, vertical: true)
                .environment(\.layoutDirection, .rightToLeft)
                .padding(.horizontal, 28)
                .padding(.top, 24)
                .padding(.bottom, 32)

            divider

            footer
                .padding(.top, 16)
                .padding(.bottom, 28)
        }
        .frame(width: Self.imageWidth)
        .background(Self.cardBackground)
        .environment(\.colorScheme, .light)
    }

    // MARK: - Surah Banner

    private var surahBanner: some View {
        Text(content.surahName)
            .customStyle(.quranTitle(size: 28), .onSurface)
            .multilineTextAlignment(.center)
            .environment(\.layoutDirection, .rightToLeft)
            .padding(.horizontal, 36)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .overlay(bannerBorders)
            .overlay(bannerDiamonds)
    }

    private var bannerBorders: some View {
        ZStack {
            Rectangle()
                .strokeBorder(Self.ornamentColor.opacity(0.55), lineWidth: 1.5)
            Rectangle()
                .strokeBorder(Self.ornamentColor.opacity(0.3), lineWidth: 1)
                .padding(5)
        }
    }

    private var bannerDiamonds: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                diamond(size: 10, opacity: 0.72).position(x: 0,   y: 0)
                diamond(size: 10, opacity: 0.72).position(x: w,   y: 0)
                diamond(size: 10, opacity: 0.72).position(x: 0,   y: h)
                diamond(size: 10, opacity: 0.72).position(x: w,   y: h)
                diamond(size:  7, opacity: 0.50).position(x: w/2, y: 0)
                diamond(size:  7, opacity: 0.50).position(x: w/2, y: h)
            }
        }
    }

    private func diamond(size: CGFloat, opacity: Double) -> some View {
        Image(systemName: "diamond.fill")
            .font(.system(size: size))
            .foregroundColor(Self.ornamentColor.opacity(opacity))
    }

    // MARK: - Divider

    private var divider: some View {
        Self.ornamentColor.opacity(0.2)
            .frame(height: 1)
            .padding(.horizontal, 32)
    }

    // MARK: - Footer

    private var footer: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Self.ornamentColor.opacity(0.1))
                    .frame(width: 36, height: 36)

                Image(systemName: "moon.stars.fill")
                    .font(.system(size: 16))
                    .foregroundColor(Self.ornamentColor.opacity(0.75))
            }

            Text(content.brandName.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .tracking(1.5)
                .foregroundColor(Self.ornamentColor.opacity(0.6))
        }
    }
}
