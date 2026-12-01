#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics

/// The page behind the Stress monitor's info button: the 0 to 3 scale and its three bands, how a reading is made, and the three views of a day.
/// It states what `WhoopStress` does; a change there is a change here.
struct NunaStressExplainView: View {
    private struct Level: Identifiable {
        let id: Int
        let color: Color
        let title: LocalizedStringKey
        let range: String
        let meaning: LocalizedStringKey
    }

    /// Highest first, the way the scale is drawn.
    private var levels: [Level] {
        let f: (Double) -> String = { String(format: "%.1f", locale: AppLanguage.activeLocale, $0) }
        return [Level(id: 2, color: NunaStressBand.high, title: "High", range: "\(f(2)) – \(f(3))", meaning: "Your body is working hard: pressure, excitement or exertion."),
                Level(id: 1, color: NunaStressBand.medium, title: "Medium", range: "\(f(1)) – \(f(1.9))", meaning: "Awake and engaged, the usual state of an ordinary day."),
                Level(id: 0, color: NunaStressBand.low, title: "Low", range: "\(f(0)) – \(f(0.9))", meaning: "Your body is at ease, as when resting or asleep.")]
    }

    var body: some View {
        NunaDetailScreen("Stress monitor", centersTitle: true) {
            VStack(alignment: .leading, spacing: 28) {
                VStack(alignment: .leading, spacing: 18) {
                    heading("Stress score")
                    scale
                    body("Stress is read on a scale of 0 to 3.")
                    ForEach(levels.reversed()) { level in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 6) {
                                Text(verbatim: level.range + " ·")
                                Text(level.title)
                            }
                            .font(.nuna(size: 16, weight: .bold)).foregroundStyle(level.color).textCase(nil)
                            body(level.meaning)
                        }
                    }
                }
                VStack(alignment: .leading, spacing: 18) {
                    heading("How PHMN measures stress")
                    inputs
                    body("Every 5 minutes the last 10 minutes of your heart rate and heart rate variability are read.")
                    body("They are compared with your own baseline: your resting heart rate and heart rate variability from your last 14 nights. A faster heart and less variability than usual raise the score.")
                    body("When the beat-to-beat data of a window is too noisy, the score uses heart rate alone.")
                    body("Nothing is shown until those 14 nights are in.")
                }
                VStack(alignment: .leading, spacing: 18) {
                    heading("Three views of a day")
                    view(.total, "The whole day, with sleep and activities. Exercise is eased toward the middle of the scale, so being active is not read as being stressed.")
                    view(.nonActivity, "Your waking time outside activities.")
                    view(.sleep, "The hours you were asleep. Lower is better.")
                }
                Text("An estimate worked out on this iPhone from your strap's data. It is not WHOOP's score and not medical advice.")
                    .font(.nuna(size: 12.5, weight: .semibold)).foregroundStyle(NunaPalette.textMuted).textCase(nil).fixedSize(horizontal: false, vertical: true)
            }
            .padding(.top, 8)
        }
    }

    private func heading(_ text: LocalizedStringKey) -> some View {
        Text(text).font(.nuna(size: 26, weight: .bold)).foregroundStyle(NunaPalette.textPrimary).textCase(nil).fixedSize(horizontal: false, vertical: true)
    }

    private func body(_ text: LocalizedStringKey) -> some View {
        Text(text).font(.nuna(size: 15.5, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).lineSpacing(3)
            .textCase(nil).fixedSize(horizontal: false, vertical: true)
    }

    private func view(_ category: NunaStressCategory, _ text: LocalizedStringKey) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                NunaIcon(name: category.icon, size: 16, weight: .bold).foregroundStyle(NunaPalette.textPrimary)
                Text(category.title).font(.nuna(size: 16, weight: .bold)).foregroundStyle(NunaPalette.textPrimary).textCase(nil)
            }
            body(text)
        }
    }

    /// The scale as a bar from 3 down to 0, with each band opening out from its stretch of it.
    private var scale: some View {
        let height: CGFloat = 252, band = height / 3
        return HStack(alignment: .top, spacing: 12) {
            RoundedRectangle(cornerRadius: 3, style: .continuous)
                .fill(LinearGradient(colors: [NunaStressBand.high, NunaStressBand.medium, NunaStressBand.low], startPoint: .top, endPoint: .bottom))
                .frame(width: 5, height: height)
            VStack(alignment: .leading, spacing: 0) {
                ForEach([3.0, 2.0, 1.0], id: \.self) { v in
                    tick(v).frame(height: band, alignment: .top)
                }
            }
            .overlay(alignment: .bottomLeading) { tick(0) }
            VStack(spacing: 0) {
                ForEach(levels) { level in
                    HStack(spacing: 14) {
                        NunaStressWedge().fill(LinearGradient(colors: [level.color.opacity(0.42), level.color.opacity(0.1)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 140, height: band - 6)
                        Text(level.title).font(.nuna(size: 14, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(level.color)
                        Spacer(minLength: 0)
                    }
                    .frame(height: band)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func tick(_ v: Double) -> some View {
        Text(verbatim: String(format: "%.1f", locale: AppLanguage.activeLocale, v)).font(.nuna(size: 17, weight: .bold, design: NunaType.design))
            .foregroundStyle(NunaPalette.textPrimary)
    }

    /// What goes into a reading.
    private var inputs: some View {
        HStack(alignment: .top, spacing: 8) {
            input("heart.fill", "Heart rate")
            input("met:heart-rate-variability", "Heart rate variability")
            input("moon.stars.fill", "14 nights")
        }
    }

    private func input(_ icon: String, _ title: LocalizedStringKey) -> some View {
        VStack(spacing: 10) {
            NunaIcon(name: icon, size: 24, weight: .bold).foregroundStyle(NunaStressBand.medium)
                .frame(width: 62, height: 62).background(NunaPalette.glassStrong, in: Circle())
            Text(title).font(.nuna(size: 12, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).multilineTextAlignment(.center)
                .textCase(nil).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

/// A band of the scale: full height where it meets the bar, drawn to a point on the right.
private struct NunaStressWedge: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addCurve(to: CGPoint(x: rect.maxX, y: rect.midY), control1: CGPoint(x: rect.minX + rect.width * 0.55, y: rect.minY),
                   control2: CGPoint(x: rect.minX + rect.width * 0.55, y: rect.midY))
        p.addCurve(to: CGPoint(x: rect.minX, y: rect.maxY), control1: CGPoint(x: rect.minX + rect.width * 0.55, y: rect.midY),
                   control2: CGPoint(x: rect.minX + rect.width * 0.55, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}
#endif
