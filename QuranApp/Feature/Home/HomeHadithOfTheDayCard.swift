//
//  HomeHadithOfTheDayCard.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 22/10/2026
//

import SwiftUI
import Core

struct HomeHadithOfTheDayCard: View {

    @ObservedObject var viewModel: HomeViewModel
    @Environment(\.colorScheme) private var colorScheme
    @State private var isImageShareFailurePresenting = false

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            cardHeader
                .padding(.horizontal, .big)
                .padding(.top, .big)
                .padding(.bottom, .md)

            ornamentSeparator
                .padding(.horizontal, .big)
                .padding(.bottom, .md)

            Text(viewModel.hadithArabic)
                .customStyle(.kitab(size: hadithFontSize, bold: true), .onSurface)
                .multilineTextAlignment(.center)
                .lineSpacing(hadithFontSize * 0.55)
                .environment(\.layoutDirection, .rightToLeft)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, .big)
                .padding(.bottom, .md)

            referenceRow
                .padding(.horizontal, .big)
                .padding(.bottom, .big)

            Divider()
                .opacity(0.08)

            cardFooter
                .padding(.horizontal, .big)
                .padding(.vertical, .sm)
        }
        .background(Color.surfaceContainerLowest)
        .customCornerRadius(20)
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(ColorStyle.outlineVariant.color.opacity(0.1), lineWidth: 1)
        )
        .padding(.horizontal, .big)
        .alert(HadithImageRenderer.shareFailureMessage,
               isPresented: $isImageShareFailurePresenting) {
            Button(HadithImageRenderer.shareFailureDismissTitle, role: .cancel) {}
        }
    }
}

// MARK: - Layout

private extension HomeHadithOfTheDayCard {

    var hadithFontSize: CGFloat {
        switch viewModel.hadithArabic.count {
        case ..<80:  return 22
        case ..<160: return 19
        case ..<280: return 17
        default:     return 15
        }
    }

    var cardHeader: some View {
        HStack(spacing: .xSm) {
            Image(systemName: "text.book.closed.fill")
                .font(.system(size: 14))
                .customForeground(.secondary)

            Text(viewModel.hadithOfTheDayTitle)
                .customStyle(.kitab(size: 12, bold: true), .onSurfaceVariant)
                .tracking(1)
                .textCase(.uppercase)

            Spacer(minLength: .no)

            Image(systemName: "chevron.forward")
                .font(.system(size: 11, weight: .semibold))
                .customForeground(.outline)
        }
    }

    var ornamentSeparator: some View {
        HStack(spacing: 8) {
            ornamentLine(reversed: false)
            Image(systemName: "diamond.fill")
                .font(.system(size: 6))
                .foregroundStyle(ColorStyle.secondary.color.opacity(0.5))
            ornamentLine(reversed: true)
        }
    }

    private func ornamentLine(reversed: Bool) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: reversed
                        ? [ColorStyle.outlineVariant.color.opacity(0.4), .clear]
                        : [.clear, ColorStyle.outlineVariant.color.opacity(0.4)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: 1)
    }

    var referenceRow: some View {
        HStack {
            Rectangle()
                .fill(ColorStyle.outlineVariant.color.opacity(0.3))
                .frame(height: 0.5)

            Text(viewModel.hadithReference)
                .customStyle(.kitab(size: 11, bold: true), .onSurfaceVariant)
                .opacity(0.6)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .truncationMode(.tail)
                .layoutPriority(1)

            Rectangle()
                .fill(ColorStyle.outlineVariant.color.opacity(0.3))
                .frame(height: 0.5)
        }
    }

    var cardFooter: some View {
        HStack(spacing: .no) {
            Button {
                viewModel.onHadithCardTapped()
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "books.vertical")
                        .font(.system(size: 12))
                    Text(viewModel.hadithOpenInLibraryTitle)
                        .customStyle(.caption2, .onSurfaceVariant)
                }
                .foregroundStyle(ColorStyle.onSurfaceVariant.color)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Spacer(minLength: .no)

            Menu {
                Button {
                    shareAsText()
                } label: {
                    Label(viewModel.hadithShareAsTextTitle, systemImage: "text.alignleft")
                }

                Button {
                    shareAsImage()
                } label: {
                    Label(viewModel.hadithShareAsImageTitle, systemImage: "photo")
                }
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: "square.and.arrow.up")
                        .font(.system(size: 12))
                    Text(viewModel.hadithShareActionTitle)
                        .customStyle(.caption2, .onSurfaceVariant)
                }
                .foregroundStyle(ColorStyle.onSurfaceVariant.color)
                .contentShape(Rectangle())
            }
        }
    }
}

// MARK: - Share

private extension HomeHadithOfTheDayCard {

    func shareAsText() {
        let text = viewModel.hadithShareText
        guard !text.isEmpty else { return }

        let vc = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        present(vc)
    }

    func shareAsImage() {
        Task { @MainActor in
            guard let image = viewModel.hadithShareImage() else {
                isImageShareFailurePresenting = true
                return
            }

            let vc = UIActivityViewController(activityItems: [image], applicationActivities: nil)
            present(vc)
        }
    }

    func present(_ vc: UIViewController) {
        guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController
        else { return }

        var top = root
        while let presented = top.presentedViewController { top = presented }
        vc.popoverPresentationController?.sourceView = top.view
        top.present(vc, animated: true)
    }
}
