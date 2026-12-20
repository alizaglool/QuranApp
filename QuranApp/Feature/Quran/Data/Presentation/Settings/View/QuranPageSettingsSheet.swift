//
//  QuranPageSettingsSheet.swift
//  QuranApp
//

import SwiftUI
import UIKit
import Core

// MARK: - QuranPageSettingsSheet

struct QuranPageSettingsSheet: View {

    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var storage = StorageManager.shared

    @State private var mushafType: MushafType = .mushaf
    @State private var scrollDirection: ScrollDirection = .horizontal
    @State private var selectedTheme: Theme = .tinted
    @State private var selectedAppearance: AppearanceMode = .system
    @State private var isBookPickerPresenting = false

    @State private var textFontSize: CGFloat = {
        let v = UserDefaults.standard.double(forKey: "mushafTextFontSize")
        return v > 0 ? CGFloat(v) : 26
    }()
    @State private var tashkilLevel: TashkilLevel = {
        TashkilLevel(rawValue: UserDefaults.standard.string(forKey: "mushafTashkilLevel") ?? "") ?? .full
    }()

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                header
                    .padding(.bottom, 24)

                sectionLabel(AppLocalizedKeys.mushafOption.value)
                    .padding(.bottom, 10)
                mushafTypeCard
                    .padding(.bottom, 24)

                sectionLabel(AppLocalizedKeys.scrollDirection.value)
                    .padding(.bottom, 10)
                scrollDirectionCard
                    .padding(.bottom, 24)

                sectionLabel(AppLocalizedKeys.theme.value)
                    .padding(.bottom, 10)
                themeCards
                    .padding(.bottom, 24)

                sectionLabel(AppLocalizedKeys.appearance.value)
                    .padding(.bottom, 10)
                appearanceCard
                    .padding(.bottom, 24)

                if mushafType != .mushaf {
                    sectionLabel(AppLocalizedKeys.textSizeSection.value)
                        .padding(.bottom, 10)
                    textSizeCard
                        .padding(.bottom, 24)
                }

                sectionLabel(AppLocalizedKeys.tashkilSection.value)
                    .padding(.bottom, 10)
                tashkilCard
                    .padding(.bottom, 28)

            }
            .padding(.horizontal, 16)
            .padding(.bottom, 40)
        }
        .background(Color.surfaceContainerLow.ignoresSafeArea())
        .appDirection()
        .onAppear { loadSettings() }
        .customSheet(isPresented: $isBookPickerPresenting, detents: [.medium, .large]) {
            TafsirBookPickerView(selectedBook: selectedBookBinding)
                .presentationDragIndicator(.visible)
        }
    }

    // MARK: - Settings I/O

    private func loadSettings() {
        guard let s = storage.getSettings() else { return }
        mushafType         = s.mushafDisplayType
        scrollDirection    = s.scrollDirection
        selectedAppearance = AppearanceMode(rawValue: s.themeMode) ?? .system
        selectedTheme      = s.selectedTheme
    }

    private func saveSettings() {
        storage.updateSettings {
            $0.mushafDisplayType = mushafType
            $0.scrollDirection   = scrollDirection
            $0.themeMode         = selectedAppearance.rawValue
            $0.selectedTheme     = selectedTheme
        }
        if case .tafsir(let id) = mushafType {
            UserDefaults.standard.set(id, forKey: "selectedTafsirBookId")
        }
    }

    private func applyTheme(_ mode: AppearanceMode) {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .forEach { $0.overrideUserInterfaceStyle = mode.uiStyle }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            Button { dismiss() } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.secondary)
                    .frame(width: 30, height: 30)
                    .background(Color.outlineVariant.opacity(0.5), in: Circle())
            }
            Spacer()
            Text(AppLocalizedKeys.pageSettings.value)
                .customStyle(.kitab(size: 17, bold: true), .onSurface)
            Spacer()
            Color.clear.frame(width: 30)
        }
        .padding(.top, 16)
    }

    private func sectionLabel(_ title: String) -> some View {
        Text(title)
            .customStyle(.kitab(size: 15, bold: true), .onSurface)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - Mushaf Type Card

    private var currentTafsirBook: TafsirBook {
        if case .tafsir(let id) = mushafType {
            return TafsirBook.find(id: id) ?? TafsirBook.arabicTafsirs[2]
        }
        return TafsirBook.arabicTafsirs[2]
    }

    private var selectedBookBinding: Binding<TafsirBook> {
        Binding(
            get: { currentTafsirBook },
            set: { book in
                mushafType = .tafsir(id: book.id)
                saveSettings()
            }
        )
    }

    private var mushafTypeCard: some View {
        VStack(spacing: 0) {
            mushafRow(.mushaf,
                      title: AppLocalizedKeys.mushafOption.value,
                      subtitle: AppLocalizedKeys.mushafMadinahSubtitle.value)
            rowDivider
            mushafRow(.text,
                      title: AppLocalizedKeys.textMushaf.value,
                      subtitle: AppLocalizedKeys.textMushafSubtitle.value)
            rowDivider
            mushafRow(.tafsir(id: currentTafsirBook.id),
                      title: currentTafsirBook.nameArabic,
                      subtitle: currentTafsirBook.author.isEmpty ? nil : currentTafsirBook.author,
                      badge: currentTafsirBook.length?.label)
            rowDivider
            bookPickerRow
        }
        .background(Color.background, in: RoundedRectangle(cornerRadius: 14))
    }

    private var rowDivider: some View {
        Rectangle()
            .fill(Color.outlineVariant.opacity(0.25))
            .frame(height: 0.5)
    }

    private func mushafRow(
        _ type: MushafType,
        title: String,
        subtitle: String?,
        badge: String? = nil
    ) -> some View {
        let selected = mushafType == type
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                mushafType = type
            }
            saveSettings()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { dismiss() }
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .customStyle(.kitab(size: 17, bold: true), .onSurface)
                    if let subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .customStyle(.kitab(size: 14), .secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                Spacer()

                Image(systemName: "checkmark")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(selected ? ColorStyle.primary.color : .clear)
                    .frame(width: 24)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var bookPickerRow: some View {
        Button { isBookPickerPresenting = true } label: {
            HStack(spacing: 12) {
                Text(AppLocalizedKeys.chooseBook.value)
                    .customStyle(.kitab(size: 15, bold: true), .primary)

                Spacer()

                Image(systemName: "chevron.forward")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(Color.outlineVariant)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    // MARK: - Scroll Direction Card

    private var scrollDirectionCard: some View {
        HStack(spacing: 4) {
            scrollDirectionButton(direction: .horizontal)
            scrollDirectionButton(direction: .vertical)
        }
        .padding(4)
        .background(Color.pickerContainer, in: RoundedRectangle(cornerRadius: 14))
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: scrollDirection)
    }

    private func animationType(for direction: ScrollDirection) -> ScrollAnimationType {
        let isSkeuomorphic = mushafType.isSkeuomorphic
        return direction == .horizontal
            ? .horizontal(isSkeuomorphic: isSkeuomorphic)
            : .vertical(isSkeuomorphic: isSkeuomorphic)
    }

    private func scrollDirectionButton(direction: ScrollDirection) -> some View {
        let selected = scrollDirection == direction
        return Button {
            withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
                scrollDirection = direction
            }
            saveSettings()
            dismiss()
        } label: {
            ScrollDirectionAnimationView(animationType: animationType(for: direction))
                .frame(width: 24, height: 30)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 11)
                        .fill(selected ? Color.pickerSelection : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selected)
    }

    // MARK: - Theme Cards

    private var themeCards: some View {
        HStack(spacing: 4) {
            themeCard(theme: .tinted,  image: "newTintedThumbnail")
            themeCard(theme: .classic, image: "newClassicThumbnail")
        }
        .padding(4)
        .background(Color.pickerContainer, in: RoundedRectangle(cornerRadius: 14))
    }

    private func themeCard(theme: Theme, image: String) -> some View {
        let selected = selectedTheme == theme
        return Button {
            selectedTheme = theme
            saveSettings()
            dismiss()
        } label: {
            Image(image)
                .resizable()
                .scaledToFit()
                .padding(.horizontal, 6)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 11)
                        .fill(selected ? Color.pickerSelection : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selected)
    }

    // MARK: - Text Size Card

    private static let fontSizePresets: [CGFloat] = [20, 24, 28, 32]

    private var textSizeCard: some View {
        HStack(spacing: 12) {
            Text(verbatim: "أ")
                .font(QuranFont.hafs.font(size: 18))
                .foregroundColor(Color.onSurface.opacity(0.5))

            HStack(spacing: 0) {
                ForEach(Self.fontSizePresets, id: \.self) { size in
                    let selected = textFontSize == size
                    Button {
                        textFontSize = size
                        UserDefaults.standard.set(Double(size), forKey: "mushafTextFontSize")
                    } label: {
                        Text(verbatim: "أ")
                            .font(QuranFont.hafs.font(size: size * 0.65 + 10))
                            .foregroundColor(selected ? Color.pickerSelectedLabel : Color.pickerUnselectedLabel.opacity(0.5))
                            .frame(maxWidth: .infinity)
                            .frame(height: 44)
                            .background(
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(selected ? Color.pickerSelection : Color.clear)
                            )
                    }
                    .buttonStyle(.plain)
                    .animation(.spring(response: 0.3, dampingFraction: 0.7), value: selected)
                    .accessibilityLabel("\(AppLocalizedKeys.textSizeSection.value) \(Int(size))")
                }
            }
            .padding(4)
            .background(Color.pickerContainer, in: RoundedRectangle(cornerRadius: 14))

            Text(verbatim: "أ")
                .font(QuranFont.hafs.font(size: 26))
                .foregroundColor(Color.onSurface.opacity(0.5))
        }
    }

    // MARK: - Tashkil Card

    private var tashkilCard: some View {
        HStack(spacing: 4) {
            ForEach(TashkilLevel.allCases, id: \.self) { level in
                let selected = tashkilLevel == level
                Button {
                    tashkilLevel = level
                    UserDefaults.standard.set(level.rawValue, forKey: "mushafTashkilLevel")
                } label: {
                    Text(level.label)
                        .customStyle(.kitab(size: 14, bold: selected))
                        .foregroundColor(selected ? Color.pickerSelectedLabel : Color.pickerUnselectedLabel.opacity(0.5))
                        .frame(maxWidth: .infinity)
                        .frame(height: 36)
                        .background(
                            RoundedRectangle(cornerRadius: 11)
                                .fill(selected ? Color.pickerSelection : Color.clear)
                        )
                }
                .buttonStyle(.plain)
                .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selected)
            }
        }
        .padding(4)
        .background(Color.pickerContainer, in: RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Appearance Card

    private var appearanceCard: some View {
        HStack(spacing: 4) {
            ForEach(AppearanceMode.allCases, id: \.self) { mode in
                appearanceOption(mode)
            }
        }
        .padding(4)
        .background(Color.pickerContainer, in: RoundedRectangle(cornerRadius: 14))
    }

    private func appearanceOption(_ mode: AppearanceMode) -> some View {
        let selected = selectedAppearance == mode
        return Button {
            selectedAppearance = mode
            applyTheme(mode)
            saveSettings()
            dismiss()
        } label: {
            Text(mode.label)
                .customStyle(.kitab(size: 14, bold: selected))
                .foregroundColor(
                    selected
                        ? Color.pickerSelectedLabel
                        : Color.pickerUnselectedLabel.opacity(0.5)
                )
                .frame(maxWidth: .infinity)
                .frame(height: 36)
                .background(
                    RoundedRectangle(cornerRadius: 11)
                        .fill(selected ? Color.pickerSelection : Color.clear)
                )
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.35, dampingFraction: 0.7), value: selected)
    }
}


// MARK: - TashkilLevel

enum TashkilLevel: String, CaseIterable {
    case full    = "full"
    case partial = "partial"
    case none    = "none"

    var label: String {
        switch self {
        case .full:    return AppLocalizedKeys.tashkilFull.value
        case .partial: return AppLocalizedKeys.tashkilPartial.value
        case .none:    return AppLocalizedKeys.tashkilNone.value
        }
    }

    func apply(to text: String) -> String {
        switch self {
        case .full:
            return text
        case .partial:
            // Keep shadda (U+0651) only; strip all other harakat and Quranic marks
            return text.unicodeScalars.filter { scalar in
                let v = scalar.value
                let isHarakat = v >= 0x064B && v <= 0x0650
                let isSukun   = v == 0x0652
                let isOther   = (v >= 0x0653 && v <= 0x065F) || (v >= 0x0610 && v <= 0x061A) ||
                                (v >= 0x06D6 && v <= 0x06DC) || (v >= 0x06DF && v <= 0x06E4) ||
                                v == 0x06E7 || v == 0x06E8 || (v >= 0x06EA && v <= 0x06ED) || v == 0x0670
                return !(isHarakat || isSukun || isOther)
            }.reduce(into: "") { $0.unicodeScalars.append($1) }
        case .none:
            return text.unicodeScalars.filter { scalar in
                let v = scalar.value
                return !((v >= 0x064B && v <= 0x065F) || (v >= 0x0610 && v <= 0x061A) ||
                         (v >= 0x06D6 && v <= 0x06DC) || (v >= 0x06DF && v <= 0x06E4) ||
                         v == 0x06E7 || v == 0x06E8 || (v >= 0x06EA && v <= 0x06ED) || v == 0x0670)
            }.reduce(into: "") { $0.unicodeScalars.append($1) }
        }
    }
}

// MARK: - AppearanceMode

enum AppearanceMode: String, CaseIterable, Identifiable {
    case system = "system"
    case light  = "light"
    case dark   = "dark"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .system: return AppLocalizedKeys.systemAppearance.value
        case .light:  return AppLocalizedKeys.lightAppearance.value
        case .dark:   return AppLocalizedKeys.darkAppearance.value
        }
    }

    var uiStyle: UIUserInterfaceStyle {
        switch self {
        case .system: return .unspecified
        case .light:  return .light
        case .dark:   return .dark
        }
    }
}
