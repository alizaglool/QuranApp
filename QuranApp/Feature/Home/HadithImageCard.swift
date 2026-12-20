//
//  HadithImageCard.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 20/12/2026.
//

import SwiftUI
import Core

struct HadithImageCardContent {
    let arabicText: String
    let reference: String
    let brandName: String
}

struct HadithImageCard: View {

    let content: HadithImageCardContent

    static let imageWidth: CGFloat = 390
    static let renderScale: CGFloat = 3

    private static let outerPadding: CGFloat = 20
    private static let cornerRadius: CGFloat = 28

    private var surfaceWidth: CGFloat {
        Self.imageWidth - Self.outerPadding * 2
    }

    private var textFontSize: CGFloat {
        switch content.arabicText.count {
        case ..<80:  return 28
        case ..<160: return 24
        case ..<280: return 20
        default:     return 17
        }
    }

    var body: some View {
        ZStack {
            backgroundGradient

            VStack(spacing: 0) {
                topOrnament
                    .padding(.top, 32)
                    .padding(.bottom, 20)

                Text(content.arabicText)
                    .customStyle(.kitab(size: textFontSize, bold: true), .onSurface)
                    .multilineTextAlignment(.center)
                    .lineSpacing(textFontSize * 0.6)
                    .fixedSize(horizontal: false, vertical: true)
                    .environment(\.layoutDirection, .rightToLeft)
                    .padding(.horizontal, 24)

                Spacer().frame(height: 24)

                divider

                Spacer().frame(height: 16)

                footer
                    .padding(.bottom, 28)
            }
            .frame(width: surfaceWidth)
            .background(surface)
            .clipShape(RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous))
            .padding(Self.outerPadding)
        }
        .frame(width: Self.imageWidth)
    }

    // MARK: - Background

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                ColorStyle.primary.color.opacity(0.95),
                ColorStyle.primaryDark.color
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    // MARK: - Ornament

    private var topOrnament: some View {
        VStack(spacing: 10) {
            Text("❝")
                .font(.system(size: 36, weight: .black))
                .foregroundStyle(ColorStyle.secondary.color.opacity(0.9))

            HStack(spacing: 8) {
                ornamentLine(reversed: false)
                ornamentDiamond
                ornamentLine(reversed: true)
            }
        }
        .padding(.horizontal, 32)
    }

    private func ornamentLine(reversed: Bool) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: reversed
                        ? [ColorStyle.secondary.color.opacity(0.5), .clear]
                        : [.clear, ColorStyle.secondary.color.opacity(0.5)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }

    private var ornamentDiamond: some View {
        Image(systemName: "diamond.fill")
            .font(.system(size: 7))
            .foregroundStyle(ColorStyle.secondary.color.opacity(0.7))
    }

    // MARK: - Divider

    private var divider: some View {
        Rectangle()
            .fill(ColorStyle.outlineVariant.color.opacity(0.25))
            .frame(height: 1)
            .padding(.horizontal, 32)
    }

    // MARK: - Footer

    private var footer: some View {
        HStack {
            Spacer()
            VStack(spacing: 5) {
                Text(content.reference)
                    .customStyle(.kitab(size: 13, bold: true), .primary)
                    .multilineTextAlignment(.center)

                Text(content.brandName)
                    .customStyle(.kitab(size: 10), .onSurfaceVariant)
            }
            Spacer()
        }
    }

    // MARK: - Surface

    private var surface: some View {
        RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
            .fill(Color.surfaceContainerLowest)
            .overlay(
                RoundedRectangle(cornerRadius: Self.cornerRadius, style: .continuous)
                    .strokeBorder(ColorStyle.primary.color.opacity(0.12), lineWidth: 1)
            )
    }
}
