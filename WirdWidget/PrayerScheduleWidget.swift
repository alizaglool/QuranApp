//
//  PrayerScheduleWidget.swift
//  WirdWidget
//
//  Created by Ali Zaghloul on 17/11/2026.
//

import SwiftUI
import WidgetKit

struct PrayerScheduleWidget: Widget {

    static let kind = "PrayerScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: PrayerScheduleWidget.kind,
                            provider: PrayerWidgetTimelineProvider()) { entry in
            PrayerScheduleWidgetView(entry: entry)
        }
        .configurationDisplayName(PrayerWidgetGalleryText.text(\.scheduleGalleryTitle))
        .description(PrayerWidgetGalleryText.text(\.scheduleGalleryDescription))
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct PrayerScheduleWidgetView: View {

    let entry: PrayerWidgetEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        content
            .prayerWidgetEnvironment(entry.snapshot)
            .prayerWidgetContainerBackground(family)
    }
}

// MARK: - Layout

private extension PrayerScheduleWidgetView {

    var isLarge: Bool { family == .systemLarge }

    @ViewBuilder
    var content: some View {
        if entry.scheduleSlots.isEmpty {
            PrayerWidgetUnavailableView(message: entry.snapshot.labels.unavailableMessage,
                                        family: family)
        } else if isLarge {
            largeContent
        } else {
            mediumContent
        }
    }

    // MARK: Medium — heroPill + two-column grid

    var mediumContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let next = entry.nextSlot {
                heroPill(next)
            }
            scheduleGrid
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .accessibilityElement(children: .combine)
    }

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
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(slot.title) \(entry.remainingText)")
    }

    func pillProgress(for slot: PrayerWidgetSlot) -> Double {
        guard let current = entry.currentSlot else { return 0 }
        let total = slot.date.timeIntervalSince(current.date)
        guard total > 0 else { return 1 }
        return min(max(entry.date.timeIntervalSince(current.date) / total, 0), 1)
    }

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

    // MARK: Large — heroPill + list rows

    var largeContent: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let next = entry.nextSlot {
                heroPill(next)
            }

            ForEach(entry.scheduleSlots) { slot in
                row(slot)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
    }

    func row(_ slot: PrayerWidgetSlot) -> some View {
        let next = isNext(slot)

        return HStack(spacing: 8) {
            Image(systemName: slot.iconName)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(next ? PrayerWidgetPalette.nextPrayer : PrayerWidgetPalette.title)
                .frame(width: 18)

            Text(slot.title)
                .font(.system(size: 15, weight: next ? .semibold : .regular))
                .foregroundStyle(next ? PrayerWidgetPalette.nextPrayer : PrayerWidgetPalette.title)
                .lineLimit(1)

            Spacer(minLength: 6)

            Text(slot.timeText)
                .font(.system(size: 15, weight: next ? .semibold : .regular).monospacedDigit())
                .foregroundStyle(next ? PrayerWidgetPalette.nextPrayer : PrayerWidgetPalette.title)
                .lineLimit(1)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(rowBackground(slot))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(slot.title) \(slot.timeText)")
    }

    @ViewBuilder
    func rowBackground(_ slot: PrayerWidgetSlot) -> some View {
        if isNext(slot) {
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(PrayerWidgetPalette.highlight)
                RoundedRectangle(cornerRadius: 2, style: .continuous)
                    .fill(PrayerWidgetPalette.nextPrayer)
                    .frame(width: 3)
                    .padding(.vertical, 4)
                    .padding(.leading, 1)
            }
        } else {
            Color.clear
        }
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
}
