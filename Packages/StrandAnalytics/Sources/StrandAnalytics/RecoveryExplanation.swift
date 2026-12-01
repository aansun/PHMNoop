import Foundation
import WhoopStore

/// Why a night's Recovery reads as it does: the signals behind it, scored from the same inputs and baselines the stored figure came from. Pure.
public enum RecoveryExplanation {
    /// How far the figure worked out here may sit from the stored one and still be the same score.
    static let agreement = 1.0

    /// The signals of the night `day`, biggest mover first. nil when the night cannot be scored, or when this formula does not give the stored
    /// figure (an imported score, or a baseline that has moved since), so reasons are never given for another number.
    public static func drivers(days: [DailyMetric], day: String, hrvEpoch: Double = 0, recoveryEpoch: Double = 0) -> [ChargeDriver]? {
        let history = days.sorted { $0.day < $1.day }
        guard let row = history.first(where: { $0.day == day }), let stored = row.recovery, let hrv = row.avgHrv, let rhr = row.restingHr else { return nil }
        let keys = history.map(\.day)
        let hrvBase = Baselines.foldHistory(history.map(\.avgHrv), dayKeys: keys, cfg: Baselines.hrvCfg, baselineEpoch: hrvEpoch)
        let rhrBase = Baselines.foldHistory(history.map { $0.restingHr.map(Double.init) }, dayKeys: keys, cfg: Baselines.restingHRCfg, baselineEpoch: recoveryEpoch)
        let respBase = Baselines.foldHistory(history.map(\.respRateBpm), dayKeys: keys, cfg: Baselines.respCfg, baselineEpoch: recoveryEpoch)
        let sleep = AnalyticsEngine.Rest.composite(daily: row).map { $0 / 100.0 } ?? row.efficiency
        guard let score = RecoveryScorer.recovery(hrv: hrv, rhr: Double(rhr), resp: row.respRateBpm, hrvBaseline: hrvBase, rhrBaseline: rhrBase,
                                                  respBaseline: respBase.usable ? respBase : nil, sleepPerf: sleep, skinTempDev: row.skinTempDevC),
              abs(score - stored) <= agreement else { return nil }
        return RecoveryScorer.chargeDrivers(hrv: hrv, rhr: Double(rhr), resp: row.respRateBpm, hrvBaseline: hrvBase, rhrBaseline: rhrBase,
                                            respBaseline: respBase.usable ? respBase : nil, sleepPerf: sleep, skinTempDev: row.skinTempDevC)
    }
}

public extension ChargeDriver {
    /// The measured figure without the engine's English wording around it ("+0.3 C"); a deviation that rounds to nothing is written "+0.0".
    var figure: String {
        let plain = valueText.replacingOccurrences(of: " vs baseline", with: "")
        return plain.hasPrefix("-0.0 ") ? "+" + plain.dropFirst() : plain
    }
    /// The figure it was compared with ("74 ms"); nil for a signal that has no learned baseline.
    var baselineFigure: String? { baselineText.isEmpty ? nil : baselineText.replacingOccurrences(of: " baseline", with: "") }
}
