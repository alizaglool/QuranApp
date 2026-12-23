//
//  UmrahJourneySummaryView.swift
//  QuranApp
//
//  Created by Ali Zaghloul on 23/12/2026.
//

import SwiftUI
import UIKit
import Core

// MARK: - Data

private struct UmrahStep {
    let title: String
    let subtitle: String?
    let bullets: [String]

    static let all: [UmrahStep] = [
        UmrahStep(
            title: "الإحرام",
            subtitle: nil,
            bullets: [
                "انوِ العمرة: (اللهم لبيك عمرة)",
                "لبيك اللهم لبيك، لبيك لا شريك لك لبيك...",
                "استمر في التلبية حتى رؤية الكعبة"
            ]
        ),
        UmrahStep(
            title: "الطواف",
            subtitle: "٧ أشواط",
            bullets: [
                "أوقف التلبية عند رؤية الكعبة",
                "ابدأ بالحجر الأسود تكبيرًا: (الله أكبر)",
                "الرمل في الأشواط الثلاثة الأولى (رجال)",
                "بين الركنين: (رَبَّنَا آتِنَا فِي الدُّنْيَا حَسَنَةً...)"
            ]
        ),
        UmrahStep(
            title: "مقام إبراهيم",
            subtitle: nil,
            bullets: [
                "غطِّ كتفك بعد الطواف",
                "(وَاتَّخِذُوا مِن مَّقَامِ إِبْرَاهِيمَ مُصَلًّى)",
                "صلِّ ركعتين: الكافرون ثم الإخلاص"
            ]
        ),
        UmrahStep(
            title: "ماء زمزم",
            subtitle: nil,
            bullets: [
                "اشرب واصبَّ على رأسك",
                "إنه طعام طُعِم وشفاء سقم",
                "انوِ حاجتك عند الشرب"
            ]
        ),
        UmrahStep(
            title: "السعي",
            subtitle: "٧ أشواط — الصفا إلى المروة",
            bullets: [
                "عند الصفا: (إِنَّ الصَّفَا وَالْمَرْوَةَ مِن شَعَائِرِ اللَّهِ...)",
                "على الصفا والمروة: استقبل القبلة، ذكر ×٣، رفع اليدين والدعاء",
                "يسرع الرجال بين العلمين الأخضرين"
            ]
        ),
        UmrahStep(
            title: "الحلق أو التقصير",
            subtitle: nil,
            bullets: [
                "الرجال: الحلق أفضل — دعا النبي ﷺ له ثلاثًا",
                "المرأة: تأخذ من رأسها قدر أنملة"
            ]
        ),
        UmrahStep(
            title: "التحلل من العمرة",
            subtitle: nil,
            bullets: [
                "تمّ أداء العمرة ولله الحمد والمنة"
            ]
        )
    ]
}

// MARK: - View

struct UmrahJourneySummaryView: View {

    @State private var shareURL: URL?

    var body: some View {
        VStack(spacing: 0) {
            sheetHeader
            ScrollView {
                stepsContent
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 32)
            }
        }
        .background(Color.background)
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
        .sheet(item: $shareURL) { url in
            ActivitySheet(items: [url])
        }
    }

    // MARK: - Header

    private var sheetHeader: some View {
        HStack {
            Text("خلاصة العمرة")
                .customStyle(.adhkar(size: 20, bold: true), .onSurface)
            Spacer()
            Button(action: generateAndSharePDF) {
                Image(systemName: "square.and.arrow.up")
                    .font(.system(size: 17, weight: .medium))
                    .customForeground(.primary)
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .padding(.top, 4)
        .padding(.bottom, 12)
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(ColorStyle.outlineVariant.color.opacity(0.3))
                .frame(height: 1)
        }
    }

    // MARK: - Steps

    private var stepsContent: some View {
        VStack(spacing: 12) {
            ForEach(Array(UmrahStep.all.enumerated()), id: \.offset) { index, step in
                UmrahStepCard(number: index + 1, step: step)
            }
        }
    }

    // MARK: - PDF

    @MainActor
    private func generateAndSharePDF() {
        let printView = UmrahJourneyPrintView()
            .frame(width: 390)
            .environment(\.layoutDirection, .rightToLeft)
        let renderer = ImageRenderer(content: printView)
        renderer.scale = 2.0
        guard let image = renderer.uiImage else { return }
        let pageSize = image.size
        let pdfRenderer = UIGraphicsPDFRenderer(bounds: CGRect(origin: .zero, size: pageSize))
        let data = pdfRenderer.pdfData { ctx in
            ctx.beginPage()
            image.draw(in: CGRect(origin: .zero, size: pageSize))
        }
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent("umrah-guide.pdf")
        try? data.write(to: url)
        shareURL = url
    }
}

// MARK: - Step Card

private struct UmrahStepCard: View {

    let number: Int
    let step: UmrahStep

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            numberBadge
            VStack(alignment: .leading, spacing: 6) {
                titleRow
                bulletsColumn
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(14)
        .background(Color.cardSurface)
        .customCornerRadius(14)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(ColorStyle.cardBorder.color, lineWidth: 1)
        )
    }

    private var numberBadge: some View {
        ZStack {
            Circle()
                .fill(ColorStyle.washPrimary.color)
                .frame(width: 34, height: 34)
            Text("\(number)")
                .customStyle(.caption2, .primary)
                .monospacedDigit()
        }
    }

    private var titleRow: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(step.title)
                .customStyle(.adhkar(size: 16, bold: true), .onSurface)
            if let subtitle = step.subtitle {
                Text(subtitle)
                    .customStyle(.caption2, .onSurfaceVariant)
            }
        }
    }

    private var bulletsColumn: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(step.bullets, id: \.self) { bullet in
                HStack(alignment: .top, spacing: 6) {
                    Circle()
                        .fill(ColorStyle.primary.color.opacity(0.5))
                        .frame(width: 4, height: 4)
                        .padding(.top, 7)
                    Text(bullet)
                        .customStyle(.caption2, .onSurfaceVariant)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }
}

// MARK: - Print View

private struct UmrahJourneyPrintView: View {

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("خلاصة العمرة")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.black)
                .padding(.bottom, 6)
            ForEach(Array(UmrahStep.all.enumerated()), id: \.offset) { index, step in
                printCard(number: index + 1, step: step)
            }
        }
        .padding(24)
        .background(Color.white)
        .environment(\.colorScheme, .light)
    }

    private func printCard(number: Int, step: UmrahStep) -> some View {
        HStack(alignment: .top, spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color(red: 0.88, green: 0.94, blue: 1.0))
                    .frame(width: 30, height: 30)
                Text("\(number)")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(Color(red: 0.18, green: 0.38, blue: 0.76))
                    .monospacedDigit()
            }
            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(step.title)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.black)
                    if let subtitle = step.subtitle {
                        Text("· \(subtitle)")
                            .font(.system(size: 12))
                            .foregroundColor(Color(white: 0.5))
                    }
                }
                ForEach(step.bullets, id: \.self) { bullet in
                    HStack(alignment: .top, spacing: 5) {
                        Text("•")
                            .font(.system(size: 11))
                            .foregroundColor(Color(white: 0.5))
                        Text(bullet)
                            .font(.system(size: 12))
                            .foregroundColor(Color(white: 0.3))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(10)
        .background(Color(white: 0.97))
        .cornerRadius(10)
    }
}

// MARK: - Activity Sheet

private struct ActivitySheet: UIViewControllerRepresentable {

    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - URL + Identifiable

extension URL: @retroactive Identifiable {
    public var id: String { absoluteString }
}
