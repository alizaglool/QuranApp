//
//  VerseImageCard.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 16/11/2026.
//

import SwiftUI
import Core

struct VerseImageCardContent {

    let verseText: String
    let verseEndGlyph: String?
    let reference: String
    let brandName: String
    let layoutDirection: LayoutDirection
}

struct VerseImageCard: View {

    let content: VerseImageCardContent

    static let imageWidth: CGFloat = 390
    static let renderScale: CGFloat = 3

    private static let outerPadding: CGFloat = 20
    private static let cornerRadius: CGFloat = 28

    private var surfaceWidth: CGFloat {
        Self.imageWidth - Self.outerPadding * 2
    }

    private var primaryTint: Color { ColorStyle.primary.color }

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
            topDecoration
                .padding(.top, 28)
                .padding(.horizontal, 36)
                .padding(.bottom, 22)

            Text(verseLine)
                .customStyle(.quranPage(size: verseFontSize), .quranText)
                .multilineTextAlignment(.center)
                .lineSpacing(verseFontSize * 0.55)
                .fixedSize(horizontal: false, vertical: true)
                .environment(\.layoutDirection, .rightToLeft)
                .padding(.horizontal, 22)

            Spacer().frame(height: 22)

            divider

            Spacer().frame(height: 14)

            footer
                .padding(.bottom, 24)
        }
        .frame(width: surfaceWidth)
        .background(surface)
        .padding(Self.outerPadding)
        .background(Color.background)
        .environment(\.layoutDirection, content.layoutDirection)
    }

    // MARK: - Top Decoration

    private var topDecoration: some View {
        HStack(spacing: 8) {
            decorationLine(reversed: false)
            decorationDiamond
            decorationLine(reversed: true)
        }
    }

    private func decorationLine(reversed: Bool) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: reversed
                        ? [primaryTint.opacity(0.35), .clear]
                        : [.clear, primaryTint.opacity(0.35)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }

    private var decorationDiamond: some View {
        Image(systemName: "diamond.fill")
            .font(.system(size: 7))
            .foregroundColor(primaryTint.opacity(0.6))
    }

    // MARK: - Divider

    private var divider: some View {
        Rectangle()
            .fill(primaryTint.opacity(0.12))
            .frame(height: 1)
            .padding(.horizontal, 28)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack(spacing: 0) {
            Spacer()

            VStack(spacing: 4) {
                Text(content.reference)
                    .customStyle(.kitab(size: 15, bold: true), .primary)
                    .multilineTextAlignment(.center)

                Text(content.brandName)
                    .customStyle(.kitab(size: 11), .onSurfaceVariant)
            }

            Spacer()
        }
    }

    // MARK: - Surface

    private var surface: some View {
        RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
            .fill(Color.surfaceContainerLow)
            .overlay(
                RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
                    .strokeBorder(primaryTint.opacity(0.13), lineWidth: 1)
            )
    }
}
