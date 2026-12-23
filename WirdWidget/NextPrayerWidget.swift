//
//  NextPrayerWidget.swift
//  WirdWidget
//
//  Created by Ali Zaghloul on 17/11/2026.
//

import SwiftUI
import WidgetKit

struct NextPrayerWidget: Widget {

    static let kind = "NextPrayerWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: NextPrayerWidget.kind,
                            provider: PrayerWidgetTimelineProvider()) { entry in
            NextPrayerWidgetView(entry: entry)
        }
        .configurationDisplayName(PrayerWidgetGalleryText.text(\.nextPrayerGalleryTitle))
        .description(PrayerWidgetGalleryText.text(\.nextPrayerGalleryDescription))
        .supportedFamilies([.systemSmall,
                            .systemMedium,
                            .accessoryCircular,
                            .accessoryRectangular,
                            .accessoryInline])
    }
}

struct NextPrayerWidgetView: View {

    let entry: PrayerWidgetEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .prayerWidgetEnvironment(entry.snapshot)
            .prayerWidgetContainerBackground(family)
    }
}

// MARK: - Layout

private extension NextPrayerWidgetView {

    @ViewBuilder
    var content: some View {
        if let slot = entry.nextSlot {
            switch family {
            case .accessoryInline:
                inlineContent(slot)
            case .accessoryCircular:
                circularContent(slot)
            case .accessoryRectangular:
                rectangularContent(slot)
            case .systemMedium:
                mediumContent(slot)
            default:
                smallContent(slot)
            }
        } else {
            PrayerWidgetUnavailableView(message: entry.snapshot.labels.unavailableMessage,
                                        family: family)
        }
    }

    func smallContent(_ slot: PrayerWidgetSlot) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            header(slot)

            Spacer(minLength: 4)

            Text(slot.title)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(PrayerWidgetPalette.title)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(slot.timeText)
                .font(.system(size: 16, weight: .medium).monospacedDigit())
                .foregroundStyle(PrayerWidgetPalette.nextPrayer)
                .lineLimit(1)

            Spacer(minLength: 6)

            countdown(for: slot)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel(slot))
    }

    func mediumContent(_ slot: PrayerWidgetSlot) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            heroPill(slot)
            scheduleGrid
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel(slot))
    }

    func rectangularContent(_ slot: PrayerWidgetSlot) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            HStack(spacing: 4) {
                Image(systemName: slot.iconName)
                    .font(.system(size: 11, weight: .medium))

                Text(slot.title)
                    .font(.system(size: 13, weight: .semibold))
                    .lineLimit(1)
            }

            Text(slot.timeText)
                .font(.system(size: 12, weight: .regular))
                .lineLimit(1)

            Text(entry.remainingText)
                .font(.system(size: 11, weight: .regular))
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel(slot))
    }

    func circularContent(_ slot: PrayerWidgetSlot) -> some View {
        VStack(spacing: 0) {
            Image(systemName: slot.iconName)
                .font(.system(size: 12, weight: .medium))

            Text(slot.timeText)
                .font(.system(size: 11, weight: .semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel(slot))
    }

    func inlineContent(_ slot: PrayerWidgetSlot) -> some View {
        Text("\(slot.title) \(slot.timeText)")
            .accessibilityLabel(accessibilityLabel(slot))
    }
}

// MARK: - Components

private extension NextPrayerWidgetView {

    func header(_ slot: PrayerWidgetSlot) -> some View {
        HStack(spacing: 4) {
            Image(systemName: slot.iconName)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(PrayerWidgetPalette.accent)

            Text(entry.snapshot.labels.nextPrayerTitle)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(PrayerWidgetPalette.caption)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    func countdown(for slot: PrayerWidgetSlot) -> some View {
        Text(slot.date, style: .timer)
            .font(.system(size: 11, weight: .semibold).monospacedDigit())
            .foregroundStyle(PrayerWidgetPalette.accent)
            .lineLimit(1)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Capsule().fill(PrayerWidgetPalette.highlight))
    }

    // MARK: Medium — Hero Pill

    func heroPill(_ slot: PrayerWidgetSlot) -> some View {
        HStack(spacing: 8) {
            Text(slot.date, style: .timer)
                .font(.system(size: 22, weight: .bold, design: .rounded).monospacedDigit())
                .foregroundStyle(PrayerWidgetPalette.title)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer(minLength: 4)

            Text(slot.title)
                .font(.system(size: 22, weight: .bold, design: .rounded))
                .foregroundStyle(PrayerWidgetPalette.title)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .environment(\.layoutDirection, .leftToRight)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity)
        .background {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.fill.secondary)
                GeometryReader { geo in
                    HStack(spacing: 0) {
                        Spacer(minLength: 0)
                        Color.white.opacity(0.15)
                            .frame(width: geo.size.width * pillProgress(for: slot))
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
        }
    }

    func pillProgress(for slot: PrayerWidgetSlot) -> Double {
        guard let current = entry.currentSlot else { return 0 }
        let total = slot.date.timeIntervalSince(current.date)
        guard total > 0 else { return 1 }
        return min(max(entry.date.timeIntervalSince(current.date) / total, 0), 1)
    }

    // MARK: Medium — Schedule Grid

    @ViewBuilder
    var scheduleGrid: some View {
        let slots = entry.scheduleSlots
        if !slots.isEmpty {
            let mid = (slots.count + 1) / 2
            HStack(alignment: .top, spacing: 0) {
                scheduleColumn(Array(slots.prefix(mid)))

                Rectangle()
                    .fill(PrayerWidgetPalette.separator)
                    .frame(width: 1)
                    .padding(.vertical, 1)
                    .padding(.horizontal, 6)

                scheduleColumn(Array(slots.suffix(slots.count - mid)))
            }
            .frame(maxWidth: .infinity)
        }
    }

    func scheduleColumn(_ slots: [PrayerWidgetSlot]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(slots) { slot in
                HStack(spacing: 4) {
                    Text(slot.title)
                        .font(.system(size: 13, weight: slotWeight(slot)))
                        .foregroundStyle(slotNameColor(slot))
                        .lineLimit(1)

                    Spacer(minLength: 2)

                    Text(slot.timeText)
                        .font(.system(size: 13, weight: slotWeight(slot)).monospacedDigit())
                        .foregroundStyle(slotTimeColor(slot))
                        .lineLimit(1)
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Helpers

    func isNext(_ slot: PrayerWidgetSlot) -> Bool { slot.id == entry.nextSlot?.id }
    func isPast(_ slot: PrayerWidgetSlot) -> Bool { slot.date < entry.date }
    func slotWeight(_ slot: PrayerWidgetSlot) -> Font.Weight { isNext(slot) ? .semibold : .regular }

    func slotNameColor(_ slot: PrayerWidgetSlot) -> Color {
        isNext(slot) ? PrayerWidgetPalette.nextPrayer : PrayerWidgetPalette.title
    }

    func slotTimeColor(_ slot: PrayerWidgetSlot) -> Color {
        isNext(slot) ? PrayerWidgetPalette.nextPrayer : PrayerWidgetPalette.title
    }

    func accessibilityLabel(_ slot: PrayerWidgetSlot) -> String {
        "\(entry.snapshot.labels.nextPrayerTitle) \(slot.title) \(slot.timeText) \(entry.remainingText)"
    }
}
