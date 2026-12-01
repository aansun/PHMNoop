#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics

/// The Health monitor and Stress monitor pair on Today: two small cards side by side. The first says how many of the five vital signs
/// (HRV, resting heart rate, blood oxygen, respiratory rate, skin temperature) sit in their usual range and opens the vital signs page;
/// the second shows the latest stress reading with its level and time and opens the stress monitor.
struct NunaMonitorPackCard: View {
    let hrv: Double?
    let restingHr: Double?
    let spo2: Double?
    let respiratory: Double?
    let skinTemp: Double?
    let stress: Double?
    let stressCurve: DaytimeStress.Result?
    /// When the newest reading was taken.
    var stressReadAt: Int?
    /// Nights read so far while the stress reading is still calibrating; nil once it is ready. Then the stress tile says so instead of a figure.
    var stressNights: Int?

    @EnvironmentObject private var repo: Repository
    @StateObject private var hrvS = NunaSeriesModel()
    @StateObject private var rhrS = NunaSeriesModel()
    @StateObject private var respS = NunaSeriesModel()
    @StateObject private var skinS = NunaSeriesModel()

    /// The vital signs the tile watches: HRV, resting heart rate, blood oxygen, respiratory rate and skin temperature. The count is
    /// always out of these, so a vital with no reading shows up as a missing one ("4/5") and not as a smaller total ("4/4").
    private static let monitored = 5

    /// Nights with a sleep reading: under seven there is no range, so nothing is judged and the tile says it is calibrating.
    private var phase: VitalRange.Phase { VitalRange.phase(nights: max(hrvS.nights, rhrS.nights)) }

    /// How many of the vital signs with a reading are in range, and how many have one.
    private var vitals: (within: Int, known: Int) {
        var within = 0, known = 0
        func tally(_ ok: Bool?) { if let ok { known += 1; if ok { within += 1 } } }
        guard phase.hasRange else { return (0, 0) }
        tally(hrv.flatMap { v in hrvS.isTypical(v, floor: 1, aboveIsGood: true) })
        tally(restingHr.flatMap { v in rhrS.isTypical(v, floor: 1, belowIsGood: true) })
        tally(spo2.map { $0 >= 95 })
        tally(respiratory.flatMap { v in respS.isTypical(v, floor: VitalRange.respiratoryFloor, belowIsGood: true) })
        tally(skinTemp.flatMap { v in skinS.skinVerdict(v).map { $0 == .inRange } })
        return (within, known)
    }

    /// The latest scored reading of the day's curve and when it was taken; the day's own score when there is no curve.
    private var reading: (value: Double, time: String?)? {
        if let curve = stressCurve, let level = StressDayCurve.latestLevel(curve) {
            let ts = stressReadAt ?? curve.timeline.last(where: { $0.level != nil })?.startTs
            return (min(max(level, 0), 3), ts.map { NunaSleepFormat.clock(Date(timeIntervalSince1970: TimeInterval($0))) })
        }
        return stress.map { (min(max($0, 0), 3), nil) }
    }

    private var stressRoute: NunaTodayRoute {
        MetricCatalog.metric(key: "stress", source: "my-whoop").map { .metric($0) } ?? .allMetrics
    }

    var body: some View {
        // Equal heights: the row is as tall as the taller card (a wrapped "Outside range" makes one), and both cards stretch to it.
        HStack(alignment: .top, spacing: 12) {
            NavigationLink(value: NunaTodayRoute.vitalSigns) { vitalTile }.buttonStyle(.plain)
            NavigationLink(value: stressRoute) { stressTile }.buttonStyle(.plain)
        }
        .fixedSize(horizontal: false, vertical: true)
        .task(id: repo.refreshSeq) {
            await hrvS.load(repo: repo, key: "hrv", source: "my-whoop", days: 400)
            await rhrS.load(repo: repo, key: "rhr", source: "my-whoop", days: 400)
            await respS.load(repo: repo, key: "resp_rate", source: "my-whoop")
            await skinS.load(repo: repo, key: "skin_temp", source: "my-whoop")
        }
    }

    // MARK: Tiles

    private func shell<Body: View>(_ title: LocalizedStringKey, @ViewBuilder _ content: () -> Body) -> some View {
        // As on the WHOOP cards: 16 pt inside, the title and a thin chevron on one line, 20 pt, then a 24 pt tile with two lines of text.
        NunaCard(small: true, padding: EdgeInsets(top: 14.5, leading: 16, bottom: 18, trailing: 16)) {
            VStack(alignment: .leading, spacing: 18.3) {
                HStack(alignment: .center, spacing: 8) {
                    Text(title).font(.nuna(size: 12, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase)
                        .foregroundStyle(NunaPalette.textPrimary).lineLimit(2).multilineTextAlignment(.leading)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.right").font(.system(size: 16, weight: .light)).foregroundStyle(NunaPalette.textSecondary)
                        .padding(.trailing, 4).offset(y: 2)
                }
                content()
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
    }

    private var vitalTile: AnyView {
        if case .calibrating(let nights) = phase, hrvS.loaded, rhrS.loaded {
            return AnyView(shell("Health monitor") {
                HStack(spacing: 8) {
                    tile(tint: NunaPalette.effortModerate) {
                        Image(systemName: "hourglass").font(.nuna(size: 11, weight: .heavy)).foregroundStyle(NunaPalette.effortModerate)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Calibrating").font(.nuna(size: 12, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(NunaPalette.effortModerate)
                        Text(verbatim: "\(nights)/\(VitalRange.calibrationNights)").font(.nuna(size: 11, weight: .semibold))
                            .foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                    }
                }
            })
        }
        return AnyView(readyVitalTile)
    }

    private var readyVitalTile: some View {
        let v = vitals
        let allIn = v.known > 0 && v.within == v.known
        let tint = v.known == 0 ? NunaPalette.textMuted : (allIn ? NunaPalette.charge : NunaPalette.warning)
        return shell("Health monitor") {
            HStack(spacing: 8) {
                tile(tint: tint) {
                    Image(systemName: v.known == 0 ? "minus" : (allIn ? "checkmark" : "exclamationmark")).font(.nuna(size: 11, weight: .heavy)).foregroundStyle(tint)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(v.known == 0 ? "No data" : (allIn ? "Within range" : "Outside range"))
                        .font(.nuna(size: 12, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(tint)
                        .lineLimit(2).fixedSize(horizontal: false, vertical: true)
                    if v.known > 0 {
                        Text(verbatim: String(localized: "\(v.within)/\(Self.monitored) Metrics")).font(.nuna(size: 11, weight: .semibold))
                            .foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                    }
                }
            }
        }
    }

    private var stressTile: AnyView {
        if let nights = stressNights {
            return AnyView(shell("Stress monitor") {
                HStack(spacing: 8) {
                    tile(tint: NunaPalette.effortModerate) {
                        Image(systemName: "hourglass").font(.nuna(size: 11, weight: .heavy)).foregroundStyle(NunaPalette.effortModerate)
                    }
                    VStack(alignment: .leading, spacing: 0) {
                        Text("Calibrating").font(.nuna(size: 12, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(NunaPalette.effortModerate)
                        Text(verbatim: "\(nights)/\(StressEngine.requiredNights)").font(.nuna(size: 11, weight: .semibold))
                            .foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                    }
                }
            })
        }
        let r = reading
        let tint: Color = r.map { NunaStressBars.color($0.value) } ?? NunaPalette.textMuted
        let word: LocalizedStringKey = r.map { NunaStressBand.word(for: $0.value) } ?? "No data"
        return AnyView(shell("Stress monitor") {
            HStack(spacing: 8) {
                tile(tint: tint) {
                    Text(verbatim: r.map { String(format: "%.1f", locale: AppLanguage.activeLocale, $0.value) } ?? "–")
                        .font(.nuna(size: 12.5, weight: .bold, design: NunaType.design)).foregroundStyle(tint).minimumScaleFactor(0.7).lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 0) {
                    Text(word).font(.nuna(size: 12, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(tint)
                    if let time = r?.time {
                        Text(verbatim: time).font(.nuna(size: 11, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                    }
                }
            }
        })
    }

    /// The small rounded square that carries the icon or the number, tinted by status.
    private func tile<Content: View>(tint: Color, @ViewBuilder _ content: () -> Content) -> some View {
        content()
            .frame(width: 24, height: 24)
            .background(tint.opacity(0.18), in: RoundedRectangle(cornerRadius: 5, style: .continuous))
    }
}
#endif
