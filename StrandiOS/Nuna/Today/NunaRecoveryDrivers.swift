#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics

/// The window behind Recovery's info button: how the score sits against the month, then what moved it, each signal with the points it took or gave
/// and its figure beside the baseline the score used. A signal can count against the score while the Health monitor still calls it usual, and this
/// is where that shows. Drawn straight on the sheet, with no cards.
struct NunaRecoveryWhySheet: View {
    /// The day the page shows ("Today"), and its score as the ring states it.
    let day: LocalizedStringKey
    let score: String
    let scoreColor: Color
    /// How the score sits against the last 30 days; nil when there is nothing to compare with.
    let summary: String?
    /// Biggest mover first; nil when the figure in the ring is not the one this phone's formula gives.
    let drivers: [ChargeDriver]?
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 4) {
                        nunaTrendsCap("Why this score")
                        Text(day).font(.nuna(size: 13, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                    }
                    Spacer(minLength: 10)
                    Button { dismiss() } label: {
                        Image(systemName: "xmark").font(.nuna(size: 15, weight: .bold)).foregroundStyle(NunaPalette.textPrimary).frame(width: 44, height: 44, alignment: .trailing)
                    }
                    .buttonStyle(.plain).accessibilityLabel(Text("Close"))
                }
                Text(verbatim: score).font(.nuna(size: 56, weight: .bold, design: NunaType.design)).foregroundStyle(scoreColor)
                if let summary {
                    Text(verbatim: summary).font(.nuna(size: 14.5, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).fixedSize(horizontal: false, vertical: true).textCase(nil)
                }
                if let drivers {
                    if let lead = lead(drivers) {
                        Text(verbatim: lead).font(.nuna(size: 17, weight: .bold)).foregroundStyle(NunaPalette.textPrimary).fixedSize(horizontal: false, vertical: true).textCase(nil).padding(.top, 4)
                    }
                    ForEach(Array(drivers.enumerated()), id: \.offset) { i, d in
                        if i > 0 { NunaDivider() }
                        row(d, largest: max(1, drivers.map { abs($0.deltaPoints) }.max() ?? 1))
                    }
                    note("Each figure is how far that signal moves the score; they are not meant to add up. A signal can lower the score while it is still within your usual range. The baseline here leans on recent nights, so it can differ from the 30-day average on the page.")
                } else {
                    note("There is no breakdown for this score: it was not worked out from this phone's signals.")
                }
            }
            .padding(.horizontal, NunaSpacing.screenH).padding(.top, 24).padding(.bottom, 32)
        }
        .scrollIndicators(.hidden)
    }

    private func note(_ text: LocalizedStringKey) -> some View {
        Text(text).font(.nuna(size: 12, weight: .semibold)).foregroundStyle(NunaPalette.textMuted).fixedSize(horizontal: false, vertical: true).textCase(nil).padding(.top, 4)
    }

    /// The largest mover in a sentence; nil when nothing moved the score by a point.
    private func lead(_ drivers: [ChargeDriver]) -> String? {
        guard let d = drivers.first, d.deltaPoints != 0 else { return nil }
        return d.deltaPoints < 0 ? String(localized: "\(Self.name(d.label)) lowered it the most.") : String(localized: "\(Self.name(d.label)) lifted it the most.")
    }

    private func row(_ d: ChargeDriver, largest: Int) -> some View {
        let color = d.deltaPoints < 0 ? NunaPalette.warning : (d.deltaPoints > 0 ? NunaPalette.charge : NunaPalette.textMuted)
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
