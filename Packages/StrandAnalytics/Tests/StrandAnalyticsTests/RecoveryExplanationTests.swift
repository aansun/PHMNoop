import XCTest
import WhoopStore
@testable import StrandAnalytics

final class RecoveryExplanationTests: XCTestCase {
    private func night(_ i: Int, hrv: Double?, rhr: Int?, recovery: Double?) -> DailyMetric {
        DailyMetric(day: String(format: "2026-01-%02d", i), totalSleepMin: 450, efficiency: 0.92, deepMin: 80, remMin: 100, lightMin: 270,
                    disturbances: nil, restingHr: rhr, avgHrv: hrv, recovery: recovery, strain: nil, exerciseCount: nil,
                    skinTempDevC: 0.1, respRateBpm: 14.2)
    }

    /// Twenty ordinary nights and one with a low HRV, whose stored Recovery is what the formula itself gives.
    private func history(storedOffset: Double = 0) -> [DailyMetric] {
        var days = (1...20).map { night($0, hrv: $0 % 2 == 0 ? 78 : 70, rhr: $0 % 2 == 0 ? 59 : 61, recovery: 60) }
        let last = night(21, hrv: 58, rhr: 61, recovery: nil)
        let all = days + [last]
        let keys = all.map(\.day)
        let hrv = Baselines.foldHistory(all.map(\.avgHrv), dayKeys: keys, cfg: Baselines.hrvCfg, baselineEpoch: 0)
        let rhr = Baselines.foldHistory(all.map { $0.restingHr.map(Double.init) }, dayKeys: keys, cfg: Baselines.restingHRCfg, baselineEpoch: 0)
        let resp = Baselines.foldHistory(all.map(\.respRateBpm), dayKeys: keys, cfg: Baselines.respCfg, baselineEpoch: 0)
        let score = RecoveryScorer.recovery(hrv: 58, rhr: 61, resp: 14.2, hrvBaseline: hrv, rhrBaseline: rhr, respBaseline: resp,
                                            sleepPerf: AnalyticsEngine.Rest.composite(daily: last).map { $0 / 100 }, skinTempDev: 0.1)!
        days.append(night(21, hrv: 58, rhr: 61, recovery: score + storedOffset))
        return days
    }

    func testALowHrvNightNamesHrvFirst() {
        let drivers = RecoveryExplanation.drivers(days: history(), day: "2026-01-21")
        XCTAssertEqual(drivers?.first?.label, "Heart rate variability")
        XCTAssertLessThan(drivers?.first?.deltaPoints ?? 0, 0)
        XCTAssertEqual(drivers?.first?.figure, "58 ms")
        XCTAssertNotNil(drivers?.first?.baselineFigure)
    }

    func testNoReasonsForAFigureTheFormulaDidNotGive() {
        XCTAssertNil(RecoveryExplanation.drivers(days: history(storedOffset: 12), day: "2026-01-21"))
    }

    func testNothingForANightThatCannotBeScored() {
        XCTAssertNil(RecoveryExplanation.drivers(days: history(), day: "2026-02-01"))
        XCTAssertNil(RecoveryExplanation.drivers(days: [night(1, hrv: nil, rhr: 60, recovery: 50)], day: "2026-01-01"))
        XCTAssertNil(RecoveryExplanation.drivers(days: [night(1, hrv: 70, rhr: 60, recovery: 50)], day: "2026-01-01"), "one night is no baseline")
    }

    func testTheEnglishWordingIsTakenOffTheFigures() {
        let skin = ChargeDriver(label: "Skin temperature", deltaPoints: -1, valueText: "+0.3 C vs baseline", baselineText: "", verdict: "")
        XCTAssertEqual(skin.figure, "+0.3 C")
        XCTAssertNil(skin.baselineFigure)
        let none = ChargeDriver(label: "Skin temperature", deltaPoints: 0, valueText: "-0.0 C vs baseline", baselineText: "", verdict: "")
        XCTAssertEqual(none.figure, "+0.0 C")
    }
}
