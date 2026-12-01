#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics

/// What moved the Recovery score: each signal, how many points it took or gave, and the figure beside the baseline the score used. A signal can
/// count against the score while the Health monitor still calls it usual, and this is where that shows.
struct NunaRecoveryDriversCard: View {
    /// Biggest mover first.
    let drivers: [ChargeDriver]

    var body: some View {
        NunaCard {
            VStack(alignment: .leading, spacing: 14) {
                nunaTrendsCap("Why this score")
                if let lead = lead {
                    Text(verbatim: lead).font(.nuna(size: 16, weight: .bold)).foregroundStyle(NunaPalette.textPrimary).fixedSize(horizontal: false, vertical: true).textCase(nil)
                }
                ForEach(Array(drivers.enumerated()), id: \.offset) { i, d in
                    if i > 0 { NunaDivider() }
                    row(d)
                }
                Text("Each figure is how far that signal moves the score; they are not meant to add up. A signal can lower the score while it is still within your usual range. The baseline here leans on recent nights, so it can differ from the 30-day average above.")
                    .font(.nuna(size: 12, weight: .semibold)).foregroundStyle(NunaPalette.textMuted).fixedSize(horizontal: false, vertical: true).textCase(nil)
            }
        }
    }

    /// The largest mover in a sentence; nil when nothing moved the score by a point.
    private var lead: String? {
        guard let d = drivers.first, d.deltaPoints != 0 else { return nil }
        return d.deltaPoints < 0 ? String(localized: "\(Self.name(d.label)) lowered it the most.") : String(localized: "\(Self.name(d.label)) lifted it the most.")
    }

    private func row(_ d: ChargeDriver) -> some View {
        let color = d.deltaPoints < 0 ? NunaPalette.warning : (d.deltaPoints > 0 ? NunaPalette.charge : NunaPalette.textMuted)
        let largest = max(1, drivers.map { abs($0.deltaPoints) }.max() ?? 1)
        return VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(verbatim: Self.name(d.label)).font(.nuna(size: 14.5, weight: .bold)).foregroundStyle(NunaPalette.textPrimary).textCase(nil)
                    Text(verbatim: figures(d)).font(.nuna(size: 12.5, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).fixedSize(horizontal: false, vertical: true).textCase(nil)
                }
                Spacer(minLength: 8)
                Text(verbatim: d.deltaPoints > 0 ? "+\(d.deltaPoints)" : (d.deltaPoints < 0 ? "−\(-d.deltaPoints)" : "0"))
                    .font(.nuna(size: 20, weight: .bold, design: NunaType.design)).foregroundStyle(color)
            }
            NunaProgressBar(fraction: d.deltaPoints == 0 ? 0 : Double(abs(d.deltaPoints)) / Double(largest), color: color)
        }
        .accessibilityElement(children: .combine)
    }

    /// "64 ms · score baseline 74 ms", with the decimal mark the rest of the page uses.
    private func figures(_ d: ChargeDriver) -> String {
        let value = Self.shown(d.figure)
        guard let base = d.baselineFigure else { return value }
        return String(localized: "\(value) · score baseline \(Self.shown(base))")
    }

    /// An engine figure as the page writes one: its decimal mark, a degree sign, and the breathing unit in the person's language.
    private static func shown(_ figure: String) -> String {
        FigureGuard.localised(figure, decimalSeparator: AppLanguage.activeLocale.decimalSeparator ?? ".")
            .replacingOccurrences(of: " C", with: " °C").replacingOccurrences(of: "br/min", with: String(localized: "br/min"))
    }

    /// The signal under the same name the panel above uses.
    private static func name(_ label: String) -> String {
        switch label {
        case "Heart rate variability": return String(localized: "Heart rate variability")
        case "Resting heart rate": return String(localized: "Resting heart rate")
        case "Respiratory rate": return String(localized: "Respiratory rate")
        case "Sleep quality": return String(localized: "Sleep performance")
        case "Skin temperature": return String(localized: "Skin temperature")
        default: return label
        }
    }
}
#endif
