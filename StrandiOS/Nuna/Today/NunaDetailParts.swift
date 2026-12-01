#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics
import WhoopStore

// MARK: - Header with the white Anya button

struct NunaDetailHeader: View {
    let title: LocalizedStringKey
    /// An SF Symbol drawn at the left of the title (the sport of a workout).
    var titleSymbol: String?
    /// A line under the title (the date and the time of a workout); with it the title is set small and in capitals, beside a larger symbol.
    var subtitle: String?
    /// An activity name whose drawn picture stands in for the symbol when it has one.
    var titleActivity: String?
    var onAnya: (() -> Void)?
    /// Extra control at the trailing edge (for example a "Today" chip), shown when there is no Anya button.
    var trailing: AnyView?
    /// The title small and in the middle of the bar, between the way back and the controls, instead of large at the left.
    var centersTitle = false
    /// False on the root of a tab: there is nothing to go back to, so the chevron is left out.
    var showsBack = true
    /// What the chevron does when it is not the navigation stack's way back (a page in a sheet or a full-screen cover closes itself).
    var onBack: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.nunaSettingsPage) private var settingsPage
    /// With the metric dropdown below, it already names the screen, so the title is left out rather than said twice.
    @Environment(\.nunaDetailSwitch) private var switcher

    private var backButton: some View {
        Button { if let onBack { onBack() } else { dismiss() } } label: {
            Image(systemName: "chevron.left").font(.nuna(size: 23, weight: .bold))
                .foregroundStyle(NunaPalette.textPrimary)
                .frame(width: 44, height: 44)
        }
        .accessibilityLabel(Text("Back"))
    }

    var body: some View {
        // Every page has its name small and in the middle. A page that sets a date and a picture beside it, or a menu that names it, keeps the left.
        if centersTitle || settingsPage || (subtitle == nil && titleSymbol == nil && switcher == nil) {
            // Side by side rather than stacked, so a wide control at the end narrows the title instead of lying over it.
            HStack(spacing: 8) {
                if showsBack { backButton }
                else if trailing != nil || onAnya != nil { Color.clear.frame(width: 44, height: 44) }
                Text(title).font(.nuna(size: settingsPage ? nunaSettingsTitleSize : 15, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase)
                    .foregroundStyle(NunaPalette.textPrimary).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity).accessibilityAddTraits(.isHeader)
                HStack(spacing: 10) {
                    if let trailing { trailing }
                    if let onAnya {
                        Button(action: onAnya) { AnyaMark(size: 32).frame(width: 44, height: 44) }.accessibilityLabel(Text("Ask Anya"))
                    }
                }
                .frame(minWidth: 44, alignment: .trailing)
            }
        } else {
            leadingTitleBar
        }
    }

    private var leadingTitleBar: some View {
        HStack(spacing: 10) {
            if showsBack { backButton }
            if switcher == nil {
                if let subtitle {
                    if let titleActivity, NunaActivityIcons.has(titleActivity) {
                        NunaActivityGlyph(name: titleActivity, size: 32).foregroundStyle(NunaPalette.textPrimary).frame(width: 36)
                    } else if let titleSymbol {
                        Image(systemName: titleSymbol).font(.nuna(size: 28, weight: .regular)).foregroundStyle(NunaPalette.textPrimary).frame(width: 36)
                    }
                    VStack(alignment: .leading, spacing: 2) {
                        Text(title).font(.nuna(size: 14, weight: .heavy)).tracking(nunaTrackingHead(0.6)).textCase(.uppercase)
                            .foregroundStyle(NunaPalette.textPrimary).lineLimit(1).accessibilityAddTraits(.isHeader)
                        Text(verbatim: subtitle).font(.nuna(size: 13, weight: .regular)).foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                            .lineLimit(1).minimumScaleFactor(0.8)
                    }
                } else {
                    if let titleSymbol {
                        Image(systemName: titleSymbol).font(.nuna(size: 22, weight: .regular)).foregroundStyle(NunaPalette.textSecondary)
                    }
                    Text(title).font(.nuna(size: 24, weight: .heavy, design: NunaType.design)).foregroundStyle(NunaPalette.textPrimary)
                }
                Spacer(minLength: 8)
            } else {
                NunaDetailSwitcher(inHeader: true)
            }
            if let trailing { trailing }
            if let onAnya {
                Button(action: onAnya) {
                    AnyaMark(size: 32).frame(width: 44, height: 44)
                }
                .accessibilityLabel(Text("Ask Anya"))
            }
        }
    }
}

/// Header + scroll + background for the Today detail screens.
struct NunaDetailScreen<Content: View>: View {
    let title: LocalizedStringKey
    var titleSymbol: String?
    var subtitle: String?
    var titleActivity: String?
    var onAnya: (() -> Void)?
    var trailing: AnyView?
    var centersTitle = false
    var showsBack = true
    var onBack: (() -> Void)?
    /// A band under the header that stays put while the page scrolls under it, such as the strap and its tabs on Device Settings.
    private var pinnedBand: AnyView?
    /// False for a page that fills the screen and keeps its parts in place, one of which (a log) scrolls inside itself.
    private var scrollsPage = true
    /// False while the page is still reading what it shows: the header is up at once and the content comes in whole (see `appears(when:)`).
    private var ready = true
    let content: Content
    init(_ title: LocalizedStringKey, titleSymbol: String? = nil, subtitle: String? = nil, titleActivity: String? = nil, onAnya: (() -> Void)? = nil, trailing: AnyView? = nil, centersTitle: Bool = false, showsBack: Bool = true, onBack: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.title = title; self.titleSymbol = titleSymbol; self.subtitle = subtitle; self.titleActivity = titleActivity; self.onAnya = onAnya; self.trailing = trailing; self.centersTitle = centersTitle; self.showsBack = showsBack; self.onBack = onBack; self.content = content()
    }
    var body: some View {
        // The header stays at the top while the page scrolls, so the way back is always in reach however long the page is.
        VStack(spacing: 0) {
            // One bar for the header and the band under it, so the backdrop behind them is cut from the top of the screen in one piece.
            VStack(spacing: 0) {
                NunaDetailHeader(title: title, titleSymbol: titleSymbol, subtitle: subtitle, titleActivity: titleActivity, onAnya: onAnya, trailing: trailing, centersTitle: centersTitle, showsBack: showsBack, onBack: onBack)
                    .padding(.horizontal, NunaSpacing.screenH).padding(.top, 8).padding(.bottom, 4)
                if let pinnedBand {
                    pinnedBand.padding(.horizontal, NunaSpacing.screenH).padding(.top, 14).padding(.bottom, 6)
                }
            }
            .background(NunaBackdrop(top: true))
            if scrollsPage {
                ScrollView {
                    VStack(spacing: NunaSpacing.section) {
                        content
                    }
                    .modifier(NunaPageArrival(ready: ready))
                    .padding(.horizontal, NunaSpacing.screenH)
                    .padding(.top, 8)
                    .padding(.bottom, 120)
                }
                .scrollIndicators(.hidden).scrollDismissesKeyboard(.interactively)
            } else {
                VStack(spacing: NunaSpacing.section) {
                    content
                }
                .modifier(NunaPageArrival(ready: ready))
                .padding(.horizontal, NunaSpacing.screenH)
                .padding(.top, 8)
                .padding(.bottom, 20)
                .frame(maxHeight: .infinity, alignment: .top)
            }
        }
        .background(NunaBackdrop())
        .toolbar(.hidden, for: .navigationBar)
    }
}

extension NunaDetailScreen {
    /// Fills the screen with the page instead of scrolling it: the parts keep their place, and a part given `maxHeight: .infinity` takes what is left.
    func fillsScreen() -> NunaDetailScreen {
        var copy = self
        copy.scrollsPage = false
        return copy
    }

    /// Holds the content back until `ready`, then fades it in, so the page is not seen filling itself with stand-ins and then jumping.
    func appears(when ready: Bool) -> NunaDetailScreen {
        var copy = self
        copy.ready = ready
        return copy
    }

    /// Keeps `band` under the header while the page scrolls under it.
    func pinned<Band: View>(@ViewBuilder _ band: () -> Band) -> NunaDetailScreen {
        var copy = self
        copy.pinnedBand = AnyView(band())
        return copy
    }
}

/// The content of a page that reads its data after it opens: out of sight until it is ready, then faded in. The content is laid out all along, so a part
/// that loads for itself still loads. A read that takes longer than `patience` seconds does not leave the page blank.
struct NunaPageArrival: ViewModifier {
    let ready: Bool
    var patience: Double = 1
    @State private var overdue = false

    func body(content: Content) -> some View {
        content
            // Only the fade is animated: the layout settling at the same moment is not.
            .animation(.easeOut(duration: 0.22)) { $0.opacity(ready || overdue ? 1 : 0) }
            .task {
                try? await Task.sleep(nanoseconds: UInt64(patience * 1_000_000_000))
                overdue = true
            }
    }
}

extension Repository {
    /// Waits for the app's first read of the database, so a screen that comes up with the app does not take "not read yet" for "no data": figures, cards
    /// and calibration notices drawn from an empty store would show for a moment and then go. Gives up after ten seconds, so that a store that cannot be
    /// opened still draws a screen. False when the calling task was cancelled while waiting.
    func nunaAwaitFirstRead() async -> Bool {
        var waited = 0
        while !loaded, !Task.isCancelled, waited < 200 {
            try? await Task.sleep(nanoseconds: 50_000_000)
            waited += 1
        }
        return !Task.isCancelled
    }
}

// MARK: - Hero card

struct NunaHeroCard<Footer: View>: View {
    let caption: LocalizedStringKey
    var chip: LocalizedStringKey?
    var chipColor: Color?
    let number: String
    var unit: String = ""
    var suffix: String = ""
    let color: Color
    let footer: Footer

    init(caption: LocalizedStringKey, chip: LocalizedStringKey? = nil, chipColor: Color? = nil, number: String,
         unit: String = "", suffix: String = "", color: Color, @ViewBuilder footer: () -> Footer) {
        self.caption = caption; self.chip = chip; self.chipColor = chipColor; self.number = number
        self.unit = unit; self.suffix = suffix; self.color = color; self.footer = footer()
    }

    var body: some View {
        NunaCard(padding: EdgeInsets(top: 22, leading: 22, bottom: 22, trailing: 22)) {
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text(caption).font(.nuna(size: 11.5, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase)
                        .foregroundStyle(NunaPalette.textSecondary)
                    Spacer()
                    if let chip { NunaChip(chip, color: chipColor) }
                }
                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text(verbatim: number)
                        .font(.nuna(size: 72, weight: .bold, design: NunaType.design)).tracking(nunaTrackingNumber(72))
                        .foregroundStyle(color)
                        .minimumScaleFactor(0.5).lineLimit(1)
                    if !unit.isEmpty {
                        Text(verbatim: unit).font(.nuna(size: 26, weight: .bold, design: NunaType.design)).foregroundStyle(NunaPalette.textSecondary)
                    }
                    if !suffix.isEmpty {
                        Text(verbatim: suffix).font(.nuna(size: 16, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary)
                    }
                }
                footer
            }
        }
    }
}

extension NunaHeroCard where Footer == EmptyView {
    init(caption: LocalizedStringKey, chip: LocalizedStringKey? = nil, chipColor: Color? = nil, number: String,
         unit: String = "", suffix: String = "", color: Color) {
        self.init(caption: caption, chip: chip, chipColor: chipColor, number: number, unit: unit, suffix: suffix,
                  color: color) { EmptyView() }
    }
}

// MARK: - Gauge hero card

/// Top card of the Charge and Effort screens: caption and status chip, a ring gauge with the score inside,
/// and a short note beside it.
struct NunaGaugeHeroCard<Note: View>: View {
    let caption: LocalizedStringKey
    var chip: LocalizedStringKey?
    var chipColor: Color?
    let fraction: Double
    let number: String
    var unit: String = ""
    var suffix: String = ""
    let color: Color
    let note: Note

    init(caption: LocalizedStringKey, chip: LocalizedStringKey? = nil, chipColor: Color? = nil, fraction: Double,
         number: String, unit: String = "", suffix: String = "", color: Color, @ViewBuilder note: () -> Note) {
        self.caption = caption; self.chip = chip; self.chipColor = chipColor; self.fraction = fraction
        self.number = number; self.unit = unit; self.suffix = suffix; self.color = color; self.note = note()
    }

    var body: some View {
        NunaCard(padding: EdgeInsets(top: 22, leading: 22, bottom: 22, trailing: 22)) {
            VStack(alignment: .leading, spacing: 14) {
                HStack {
                    Text(caption).font(.nuna(size: 11.5, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase)
                        .foregroundStyle(NunaPalette.textSecondary)
                    Spacer()
                    if let chip { NunaChip(chip, color: chipColor) }
                }
                HStack(spacing: 20) {
                    NunaRingGauge(fraction: fraction, color: color, size: 128, lineWidth: 12) {
                        VStack(spacing: 0) {
                            HStack(alignment: .firstTextBaseline, spacing: 1) {
                                Text(verbatim: number).font(.nuna(size: 34, weight: .bold, design: NunaType.design))
                                    .foregroundStyle(NunaPalette.textPrimary).minimumScaleFactor(0.6).lineLimit(1)
                                if !unit.isEmpty && number != "–" {
                                    Text(verbatim: unit).font(.nuna(size: 14, weight: .bold)).foregroundStyle(NunaPalette.textSecondary)
                                }
                            }
                            if !suffix.isEmpty {
                                Text(verbatim: suffix).font(.nuna(size: 12, weight: .bold)).foregroundStyle(NunaPalette.textSecondary)
                            }
                        }
                    }
                    note
                    Spacer(minLength: 0)
                }
            }
        }
    }
}

// MARK: - Score hero (big ring, no card) and its contributor list

/// The top of the Charge, Effort and Rest screens: a large ring straight on the screen (no card) with the score inside and its
/// name underneath, the status chip above and a short note below. The contributors follow as plain rows.
/// The "i" button that opens or closes a short explanation under a ring, the same control as on the Stress screen.
struct NunaInfoButton: View {
    @Binding var isOn: Bool
    var body: some View {
        Button { withAnimation(.snappy) { isOn.toggle() } } label: {
            Image(systemName: "info").font(.nuna(size: 14, weight: .bold)).foregroundStyle(isOn ? NunaPalette.textPrimary : NunaPalette.textSecondary)
                .frame(width: 32, height: 32)
                .background(isOn ? NunaPalette.glassStrong : .clear, in: RoundedRectangle(cornerRadius: NunaRadius.iconButton, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("About this score"))
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

struct NunaScoreHero<Note: View>: View {
    let caption: LocalizedStringKey
    var chip: LocalizedStringKey?
    var chipColor: Color?
    let fraction: Double
    let number: String
    var unit: String = ""
    var suffix: String = ""
    /// The word under the figure inside the ring; nil leaves it out.
    var name: LocalizedStringKey?
    let color: Color
    let note: Note
    /// Colour of the word in the ring (a verdict in place of the metric name); nil keeps the ink colour.
    var nameColor: Color?
    /// Colours the ring runs through (Effort); nil keeps `color`.
    var gradient: [Color]?
    /// The day's aim as part of the ring (0...1); Effort draws it grey with a white mark at its minimum.
    var target: ClosedRange<Double>?
    /// Whether there is anything to explain; without it the info button is left out.
    var hasNote = true
    /// False when the screen puts the day and the info button in its own header: the ring then starts the hero.
    var showsCaptionRow = true
    /// A word above the figure inside the ring (the score's name), light and spaced; nil leaves the ring as it was.
    var ringTitle: LocalizedStringKey?
    /// Three short bars under the name inside the ring, the one that applies lit (poor, sufficient, optimal); nil leaves them out.
    var ringLevel: NunaLevel?
    /// The ring's diameter (300 by default); the stroke and the figures inside scale with it.
    var ringSize: CGFloat = 300
    /// The info state, when the screen owns the button; nil keeps the hero's own.
    var externalInfo: Binding<Bool>?
    @State private var ownInfo = false
    private var showInfo: Bool { externalInfo?.wrappedValue ?? ownInfo }

    init(caption: LocalizedStringKey, chip: LocalizedStringKey? = nil, chipColor: Color? = nil, fraction: Double, number: String,
         unit: String = "", suffix: String = "", name: LocalizedStringKey? = nil, nameColor: Color? = nil, gradient: [Color]? = nil, target: ClosedRange<Double>? = nil, color: Color, hasNote: Bool = true,
         showsCaptionRow: Bool = true, ringTitle: LocalizedStringKey? = nil, ringLevel: NunaLevel? = nil, ringSize: CGFloat = 300, info: Binding<Bool>? = nil, @ViewBuilder note: () -> Note) {
        self.caption = caption; self.chip = chip; self.chipColor = chipColor; self.fraction = fraction; self.number = number
        self.unit = unit; self.suffix = suffix; self.name = name; self.nameColor = nameColor; self.gradient = gradient; self.target = target; self.color = color; self.hasNote = hasNote; self.note = note()
        self.showsCaptionRow = showsCaptionRow; self.ringTitle = ringTitle; self.ringLevel = ringLevel; self.ringSize = ringSize; self.externalInfo = info
    }

    var body: some View {
        VStack(spacing: 16) {
            if showsCaptionRow {
                HStack {
                    Text(caption).font(.nuna(size: 11.5, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(NunaPalette.textSecondary)
                    Spacer()
                    if let chip { NunaChip(chip, color: chipColor) }
                    if hasNote { NunaInfoButton(isOn: $ownInfo) }
                }
            }
            NunaRingGauge(fraction: fraction, color: color, gradient: gradient, target: target, size: ringSize, lineWidth: 24 * ringSize / 300) {
                VStack(spacing: 6) {
                    if let ringTitle {
                        Text(ringTitle).font(.nuna(size: 22 * ringSize / 300, weight: .medium)).tracking(3).textCase(.uppercase).foregroundStyle(NunaPalette.textSecondary)
                    }
                    HStack(alignment: .firstTextBaseline, spacing: 2) {
                        Text(verbatim: number).font(.nuna(size: 84 * ringSize / 300, weight: .bold, design: NunaType.design)).tracking(nunaTrackingNumber(84 * ringSize / 300))
                            .foregroundStyle(NunaPalette.textPrimary).minimumScaleFactor(0.5).lineLimit(1)
                        if !unit.isEmpty && number != "–" {
                            Text(verbatim: unit).font(.nuna(size: 34 * ringSize / 300, weight: .bold, design: NunaType.design)).foregroundStyle(NunaPalette.textPrimary)
                        }
                    }
                    if !suffix.isEmpty { Text(verbatim: suffix).font(.nuna(size: 13, weight: .bold)).foregroundStyle(NunaPalette.textSecondary) }
                    if let name { Text(name).font(.nuna(size: 15, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(nameColor ?? NunaPalette.textPrimary) }
                    if let ringLevel {
                        HStack(spacing: 4) {
                            ForEach(0..<3, id: \.self) { i in
                                Capsule().fill(ringLevel.rawValue == i ? ringLevel.color : NunaPalette.ink.opacity(0.14)).frame(width: 22, height: 4)
                            }
                        }
                        .padding(.top, 8)
                    }
                }
            }
            .frame(maxWidth: .infinity)
            if showInfo && hasNote { note.multilineTextAlignment(.center).frame(maxWidth: .infinity).transition(.opacity) }
        }
    }
}

/// One contributor under a score: icon, UPPERCASE name, value and a small triangle for the move against yesterday
/// (green when it is the good way, amber when it is not, neutral when it does not matter which way).
struct NunaContributorRow: View {
    let title: LocalizedStringKey
    let icon: String
    let value: String?
    var unit = ""
    var delta: Double?
    /// nil: direction is neutral; true: a fall is the good move; false: a rise is the good move.
    var downIsGood: Bool?
    var decimals = 0

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.nuna(size: 18, weight: .regular)).foregroundStyle(NunaPalette.textSecondary).frame(width: 28)
            Text(title).font(.nuna(size: 13.5, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase).foregroundStyle(NunaPalette.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 8)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(verbatim: value ?? "–").font(.nuna(size: 22, weight: .bold, design: NunaType.design)).foregroundStyle(NunaPalette.textPrimary)
                if value != nil, !unit.isEmpty { Text(verbatim: unit).font(.nuna(size: 12, weight: .bold)).foregroundStyle(NunaPalette.textSecondary) }
            }
            // A fixed slot, empty or not: a row with no change marker keeps its figure in line with the rows that have one.
            Color.clear.frame(width: 14, height: 10).overlay { marker }
        }
        .padding(.vertical, 16)
        .contentShape(Rectangle())
    }

    @ViewBuilder private var marker: some View {
        let step = decimals == 0 ? 0.5 : 0.05
        if let delta, abs(delta) >= step {
            let good: Bool? = downIsGood.map { (delta < 0) == $0 }
            let tint: Color = good.map { $0 ? NunaPalette.charge : NunaPalette.warning } ?? NunaPalette.textSecondary
            Image(systemName: delta > 0 ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill").font(.nuna(size: 10)).foregroundStyle(tint)
        } else if delta != nil {
            Image(systemName: "minus").font(.nuna(size: 10, weight: .bold)).foregroundStyle(NunaPalette.textMuted)
        }
    }
}

/// Rows separated by hairlines, straight on the screen.
struct NunaPlainList<Content: View>: View {
    @ViewBuilder let content: Content
    var body: some View {
        VStack(spacing: 0) {
            Rectangle().fill(NunaPalette.hairline).frame(height: 1)
            content
        }
    }
}

// MARK: - Footnote: "What affects it" and "How it's calculated"

struct NunaExpandRow: View {
    let title: LocalizedStringKey
    /// Kept so the call sites read the same; a footnote has no second line.
    var subtitle: LocalizedStringKey = ""
    var systemImage = "info.circle"
    let text: LocalizedStringKey
    /// Text already put together in code (an explanation with a list of what affects the figure); it replaces `text`.
    var plain: String?

    init(title: LocalizedStringKey, subtitle: LocalizedStringKey = "", systemImage: String = "info.circle", text: LocalizedStringKey) {
        self.title = title; self.subtitle = subtitle; self.systemImage = systemImage; self.text = text
    }

    init(title: LocalizedStringKey, systemImage: String = "info.circle", plain: String) {
        self.title = title; self.systemImage = systemImage; self.text = ""; self.plain = plain
    }

    /// A footnote, not a card: an info mark and a title, then the explanation, in a darker grey straight on the screen's background. It is
    /// background reading (what affects it, how it is worked out), so it is always open and never competes with the figures above it.
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: "info.circle").font(.nuna(size: 14, weight: .semibold))
                Text(title).font(.nuna(size: 14.5, weight: .bold)).textCase(nil)
            }
            Group { if let plain { Text(verbatim: plain) } else { Text(text) } }
                .font(.nuna(size: 13.5, weight: .medium)).lineSpacing(3).fixedSize(horizontal: false, vertical: true).textCase(nil)
        }
        .foregroundStyle(NunaPalette.textMuted)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 4)
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Charts

/// Charge zone colour: green 67+, yellow 34 to 66, red 0 to 33.
func nunaChargeColor(_ v: Double) -> Color { NunaScoreStyle.chargeColor(v) }

/// The same three zones for text.
func nunaChargeTextColor(_ v: Double) -> Color { nunaChargeColor(v) }

/// Effort on the stored 0-100 axis, by how hard the day was: minimal is dark blue, moderate blue, all out light blue.
func nunaEffortColor(_ stored: Double) -> Color { NunaScoreStyle.effortColor(stored) }

func nunaEffortTextColor(_ stored: Double) -> Color { nunaEffortColor(stored) }

/// Today's Effort aim from Charge, as a stretch of the ring (0...1): the better the body is ready, the more it can take. nil while Charge is unknown.
func nunaEffortTargetFractions(charge: Double?) -> ClosedRange<Double>? { NunaScoreStyle.effortTarget(charge: charge) }

/// The colours an Effort ring runs through, from dark blue up to the level reached.
func nunaEffortRingColors(_ stored: Double) -> [Color] { NunaScoreStyle.effortGradient(stored) }

/// Rest, by how well the night went: excellent green, good lime, fair amber, low red.
func nunaRestColor(_ v: Double) -> Color { NunaScoreStyle.restColor(v) }

func nunaRestTextColor(_ v: Double) -> Color { NunaScoreStyle.restTextColor(v) }

/// The word for a Rest score, the same on every screen.
func nunaRestWord(_ v: Double) -> LocalizedStringKey {
    v >= 85 ? "Excellent" : (v >= 70 ? "Good" : (v >= 50 ? "Fair" : "Low"))
}

/// The five heart-rate zone colours, Zone 1 first: every zone list and chart draws them the same.
let nunaHRZoneColors: [Color] = [NunaPalette.zoneBase, NunaPalette.rest, NunaPalette.charge, NunaPalette.warning, NunaPalette.alert]

/// A row of colour keys: a swatch and "range word" for each zone. Three sit in one row; four go two by two.
struct NunaZoneKey: View {
    let zones: [(color: Color, range: String, word: LocalizedStringKey)]

    private func item(_ i: Int) -> some View {
        HStack(spacing: 6) {
            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(zones[i].color).frame(width: 10, height: 10)
            (Text(verbatim: zones[i].range + " ") + Text(zones[i].word)).font(.nuna(size: 12, weight: .semibold))
                .foregroundStyle(NunaPalette.textSecondary).textCase(nil).lineLimit(1).minimumScaleFactor(0.8)
        }
    }

    var body: some View {
        if zones.count > 3 {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 0) { item(0).frame(maxWidth: .infinity, alignment: .leading); item(1).frame(maxWidth: .infinity, alignment: .leading) }
                HStack(spacing: 0) { item(2).frame(maxWidth: .infinity, alignment: .leading); item(3).frame(maxWidth: .infinity, alignment: .leading) }
            }
        } else {
            HStack(spacing: 14) {
                ForEach(zones.indices, id: \.self) { item($0) }
                Spacer(minLength: 0)
            }
        }
    }
}

/// "5 Okt"-style date for chart axes (day and month, in the app language).
func nunaAxisDate(_ d: Date) -> String {
    let f = DateFormatter(); f.locale = AppLanguage.activeLocale; f.setLocalizedDateFormatFromTemplate("d MMM")
    return f.string(from: d)
}

/// Start, middle and end dates under a chart, each with day and month.
struct NunaDateAxis: View {
    let dates: [Date]
    var body: some View {
        if let first = dates.first, let last = dates.last {
            HStack {
                Text(verbatim: nunaAxisDate(first))
                Spacer()
                if dates.count > 4 { Text(verbatim: nunaAxisDate(dates[dates.count / 2])); Spacer() }
                Text(verbatim: nunaAxisDate(last))
            }
            .font(.nuna(size: 11.5, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).textCase(nil)
        }
    }
}

/// Rounded vertical bars, one per day. Real values are written above the bars (every bar up to 14 days,
/// otherwise the highest and the latest), and the dates sit underneath.
struct NunaColorBars: View {
    let values: [Double?]
    let dates: [Date]
    let maxValue: Double
    let color: (Double) -> Color
    var format: (Double) -> String = { String(format: "%.0f", $0) }
    var height: CGFloat = 130

    var body: some View {
        let present = values.compactMap { $0 }
        let topIdx = values.indices.max(by: { (values[$0] ?? -1) < (values[$1] ?? -1) })
        let lastIdx = values.indices.last(where: { values[$0] != nil })
        let dense = values.count > 14
        let spread = values.count <= 14
        VStack(spacing: 8) {
            GeometryReader { geo in
                let gap: CGFloat = values.count > 40 ? 2 : 5
                let cell = geo.size.width / CGFloat(max(values.count, 1))
                let w = spread ? min(30, max(8, cell - 6))
                               : min(28, max(2, (geo.size.width - gap * CGFloat(max(values.count - 1, 0))) / CGFloat(max(values.count, 1))))
                let barMax = height - 16
                HStack(alignment: .bottom, spacing: spread ? 0 : gap) {
                    ForEach(values.indices, id: \.self) { i in
                        VStack(spacing: 2) {
                            if let v = values[i], !dense || i == topIdx || i == lastIdx {
                                Text(verbatim: format(v)).font(.nuna(size: 9.5, weight: .bold)).monospacedDigit()
                                    .foregroundStyle(NunaPalette.textSecondary).fixedSize().frame(width: w)
                                    // keep the last label inside the card
                                    .offset(x: (dense && i >= values.count - 2) ? -8 : 0)
                            } else { Color.clear.frame(width: w, height: 12) }
                            if let v = values[i] {
                                RoundedRectangle(cornerRadius: min(5, w / 2), style: .continuous).fill(color(v))
                                    .frame(width: w, height: max(5, barMax * CGFloat(min(max(v / maxValue, 0), 1))))
                            } else {
                                RoundedRectangle(cornerRadius: min(5, w / 2), style: .continuous).fill(NunaPalette.ink.opacity(0.06))
                                    .frame(width: w, height: 5)
                            }
                        }
                        .frame(width: spread ? cell : nil)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                .overlay {
                    if present.isEmpty {
                        Text("No data in this period").font(.nuna(size: 14, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                    }
                }
            }
            .frame(height: height)
            if values.count <= 7, dates.count == values.count {
                HStack(spacing: 0) {
                    ForEach(dates.indices, id: \.self) { i in
                        Text(verbatim: nunaAxisDate(dates[i])).font(.nuna(size: 10, weight: .semibold)).textCase(nil)
                            .foregroundStyle(NunaPalette.textSecondary).lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity)
                    }
                }
            } else if !dates.isEmpty { NunaDateAxis(dates: dates) }
        }
        .accessibilityHidden(true)
    }
}

/// Tall capsule columns for a week, one per day, with the real value above and weekday plus date below.
struct NunaColumns: View {
    struct Item: Identifiable {
        let id = UUID(); let weekday: String; let date: Date; let fraction: Double?; let valueText: String?
        var highlight = false
        /// Overrides the column colour (Charge uses its three zones).
        var color: Color?
    }
    let items: [Item]
    let color: Color
    var highlightColor: Color?
    var showsDates = true
    /// Where a target sits on the columns, 0 to 1 of their height: a dashed line across them.
    var target: Double?
    /// Set to make a column touchable: a tap hands back the day of the column.
    var onSelect: ((Date) -> Void)?

    var body: some View {
        HStack(alignment: .bottom, spacing: 4) {
            ForEach(items) { item in
                VStack(spacing: 6) {
                    Text(verbatim: item.valueText ?? "–").font(.nuna(size: 10.5, weight: .bold)).monospacedDigit()
                        .foregroundStyle(item.highlight ? NunaPalette.textPrimary : NunaPalette.textSecondary)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    ZStack(alignment: .bottom) {
                        RoundedRectangle(cornerRadius: NunaRadius.pill, style: .continuous).fill(NunaPalette.ink.opacity(0.08)).frame(width: 30, height: 110)
                        RoundedRectangle(cornerRadius: NunaRadius.pill, style: .continuous).fill(item.color ?? (item.highlight ? (highlightColor ?? color) : color))
                            .frame(width: 30, height: max(14, 110 * CGFloat(min(max(item.fraction ?? 0, 0), 1))))
                            .opacity(item.fraction == nil ? 0 : 1)
                    }
                    .frame(maxWidth: .infinity).frame(height: 110)
                    .overlay(alignment: .bottom) {
                        if let target {
                            // One dash per column, wider than the column by the gap on each side, so they read as one line across the week.
                            NunaTargetLine().frame(height: 1.5).padding(.horizontal, -2)
                                .offset(y: -110 * CGFloat(min(max(target, 0), 1)))
                        }
                    }
                    VStack(spacing: 1) {
                        Text(verbatim: item.weekday).font(.nuna(size: 11, weight: .bold)).textCase(nil).foregroundStyle(NunaPalette.textPrimary.opacity(item.highlight ? 1 : 0.8))
                        if showsDates {
                            Text(verbatim: nunaAxisDate(item.date)).font(.nuna(size: 9.5, weight: .semibold)).textCase(nil).foregroundStyle(NunaPalette.textSecondary)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                    }
                }
                .frame(maxWidth: .infinity)
                .contentShape(Rectangle())
                .onTapGesture { onSelect?(item.date) }
            }
        }
        .accessibilityHidden(true)
    }
}

private extension TrendChart {
    /// A week is labelled under every reading; a longer window keeps the chart's own grid and the date row beneath it.
    func perWeekAxis(_ dates: [Date]?) -> TrendChart {
        if let dates { return perReadingAxis(dates) }
        return hidingXAxisLabels()
    }
}

/// NOOP's own "Line2" trend chart (`TrendChart`), set up to be read at a glance: open rings on each reading with its value
/// above (while there are 60 or fewer), a shaded typical range with a legend when the metric has one, month-over-day labels on
/// the axis, and, on a window of several months, thin raw readings with one average line per month and its move against the
/// month before. Every value drawn is a stored reading; days without one are simply absent from the line.
struct NunaLine2Chart: View {
    let points: [(date: Date, value: Double)]
    var color: Color = NunaPalette.textPrimary
    var decimals = 0
    var baseline: Double?
    /// Widens the scale to take in the baseline, for one that is the point of the chart (the calendar age beside the fitness age) and not just a mark.
    var baselineInRange = false
    /// A second line drawn beside the readings in `referenceColor` (the calendar age beside the fitness age, or 1.0x beside the pace), and the number of decimals of
    /// the value under its last ring; `labelsReference` off leaves that value out.
    var reference: [(date: Date, value: Double)] = []
    var referenceColor: Color = NunaPalette.textPrimary
    var referenceDecimals = 0
    var labelsReference = true
    /// Rings on the reference readings; false draws its line alone.
    var marksReference = true
    /// Only the latest reading carries its number, and no area is filled under the line (the fitness age and pace trends).
    var lastValueOnly = false
    /// A short run of points is drawn as the days of a week (Mon over 5); false for a run of weekly or monthly readings, which are named by their dates.
    var weekdayAxis = true
    /// The wearer's typical range for this metric (their own baseline band), shaded behind the line.
    var band: ClosedRange<Double>?
    /// Which way is better, for colouring the move between monthly averages.
    var higherIsBetter = true
    var height: CGFloat = 190

    private func format(_ v: Double) -> String { String(format: "%.\(decimals)f", locale: AppLanguage.activeLocale, v) }

    /// One average per calendar month for a long window (3 to 8 months), with the percentage move against the month before.
    private var monthlyAverages: [TrendSegmentAverage] {
        guard points.count > 60, let first = points.first?.date, let last = points.last?.date, last.timeIntervalSince(first) > 75 * 86400 else { return [] }
        let cal = Calendar.current
        let groups = Dictionary(grouping: points) { cal.dateComponents([.year, .month], from: $0.date) }
        let months = groups.values.map { $0.sorted { $0.date < $1.date } }.sorted { ($0.first?.date ?? .distantPast) < ($1.first?.date ?? .distantPast) }
        guard months.count >= 3, months.count <= 8 else { return [] }
        var out: [TrendSegmentAverage] = []
        var prev: Double?
        for m in months {
            guard let first = m.first, let last = m.last, m.count >= 7 else { continue }
            let avg = m.map(\.value).reduce(0, +) / Double(m.count)
            var delta: String?
            var deltaColor = NunaPalette.textPrimary
            if let p = prev, p != 0 {
                let pct = (avg - p) / abs(p) * 100
                delta = String(format: "%+.0f%%", locale: AppLanguage.activeLocale, pct)
                deltaColor = (pct >= 0) == higherIsBetter ? NunaPalette.charge : NunaPalette.warning
            }
            out.append(TrendSegmentAverage(start: first.date, end: last.date, value: avg, valueText: format(avg), deltaText: delta, deltaColor: deltaColor))
            prev = avg
        }
        return out
    }

    /// "Mon" over "5", as in the reference week chart.
    private static func weekdayOverDay(_ d: Date) -> String {
        let w = DateFormatter(); w.locale = AppLanguage.activeLocale; w.setLocalizedDateFormatFromTemplate("EEE")
        return w.string(from: d) + "\n" + String(Calendar.current.component(.day, from: d))
    }

    var body: some View {
        let vals = points.map(\.value)
        if vals.count >= 2, let lo = vals.min(), let hi = vals.max() {
            let segments = monthlyAverages
            let long = !segments.isEmpty
            let week = points.count <= 8 && weekdayAxis
            let widened: Double? = baselineInRange ? baseline : nil
            let ref = reference.map(\.value)
            let floor = min(lo, band?.lowerBound ?? lo, widened ?? lo, ref.min() ?? lo), ceil = max(hi, band?.upperBound ?? hi, widened ?? hi, ref.max() ?? hi)
            let pad = max((ceil - floor) * 0.15, 0.5)
            VStack(alignment: .leading, spacing: 8) {
                if band != nil {
                    HStack(spacing: 6) {
                        Spacer(minLength: 0)
                        RoundedRectangle(cornerRadius: 2, style: .continuous).fill(NunaPalette.textSecondary.opacity(0.35)).frame(width: 9, height: 9)
                        Text("Typical range").font(.nuna(size: 10.5, weight: .heavy)).tracking(nunaTrackingLabel).textCase(.uppercase)
                            .foregroundStyle(NunaPalette.textSecondary)
                    }
                }
                TrendChart(
                    points: points.map { TrendPoint(date: $0.date, value: $0.value) },
                    gradient: Gradient(colors: [color, color]),
                    valueRange: (floor - pad)...(ceil + pad * (long ? 2.4 : 1.6)),
                    showsArea: !long && !lastValueOnly,
                    showsPointValues: !long,
                    baselineValue: baseline,
                    height: height,
                    valueFormat: { format($0) },
                    dateFormat: { TrendChart.defaultDateString($0) },
                    xAxisDateFormat: { week ? Self.weekdayOverDay($0) : TrendChart.line2AxisDateString($0) }
                )
                .pointValueStride(lastValueOnly ? vals.count + 1 : max(1, Int((Double(vals.count) / 12).rounded(.up))))
                .typicalRange(band)
                .hollowPoints(fill: long ? nil : NunaPalette.card, labelColor: color)
                .referenceSeries(reference.map { TrendPoint(date: $0.date, value: $0.value) }, color: referenceColor, labelled: labelsReference, marks: marksReference,
                                 format: { String(format: "%.\(referenceDecimals)f", locale: AppLanguage.activeLocale, $0) })
                .line(width: long ? 1 : 2.5, opacity: long ? 0.6 : 1)
                .segmentAverages(segments)
                .perWeekAxis(week ? points.map(\.date) : nil)
                if !week { NunaDateAxis(dates: points.map(\.date)) }
            }
        } else {
            Text(vals.count == 1 ? "Not enough data yet" : "No data in this period")
                .font(.nuna(size: 14, weight: .semibold)).foregroundStyle(NunaPalette.textSecondary).textCase(nil)
                .frame(maxWidth: .infinity, minHeight: 120).textCase(nil)
        }
    }
}

// MARK: - Stress bars (one bar per timeline point, coloured by stress band)

struct NunaStressBars: View {
    let points: [DaytimeStress.HourPoint]
    var height: CGFloat = 96

    /// The one set of band colours, shared with the gauge and the Stress monitor.
    static func color(_ level: Double) -> Color { NunaStressBand.color(for: level) }

    var body: some View {
        GeometryReader { geo in
            let gap: CGFloat = points.count > 30 ? 2 : 3
            let w = min(22, max(2, (geo.size.width - gap * CGFloat(max(points.count - 1, 0))) / CGFloat(max(points.count, 1))))
            ZStack(alignment: .bottomLeading) {
                // The Medium and High thresholds, as in the mockup's dashed guides.
                ForEach([1.0, 2.0], id: \.self) { lvl in
                    Path { p in
                        let y = geo.size.height * CGFloat(1 - lvl / 3)
                        p.move(to: CGPoint(x: 0, y: y)); p.addLine(to: CGPoint(x: geo.size.width, y: y))
                    }
                    .stroke(NunaPalette.ink.opacity(0.12), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }
                HStack(alignment: .bottom, spacing: gap) {
                    ForEach(points.indices, id: \.self) { i in
                        if let l = points[i].level {
                            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(Self.color(l).opacity(l < 1 ? 0.85 : 0.95))
                                .frame(width: w, height: max(5, geo.size.height * CGFloat(min(l, 3) / 3)))
                        } else {
                            RoundedRectangle(cornerRadius: 3, style: .continuous).fill(NunaPalette.ink.opacity(points[i].maskedForActivity ? 0.14 : 0.05))
                                .frame(width: w, height: 5)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

// MARK: - Series helper

/// One metric's daily values over the last `days` days (oldest first), nil where missing.
@MainActor
final class NunaSeriesModel: ObservableObject {
    @Published private(set) var byDay: [String: Double] = [:]
    @Published private(set) var loaded = false

    /// Fills the series from values the caller already has (the water log, which is not a metric series), one value per day key.
    func set(_ points: [(day: String, value: Double)]) {
        byDay = Dictionary(points.map { ($0.day, $0.value) }, uniquingKeysWith: { _, last in last })
        loaded = true
    }

    /// `also` is a second source merged on top (a value typed in by hand wins over the imported one for that day).
    func load(repo: Repository, key: String, source: String, days: Int = 190, also: String? = nil) async {
        guard await repo.nunaAwaitFirstRead() else { return }
        let s = await repo.exploreSeries(key: key, source: source, days: days)
        var map = Dictionary(s.map { ($0.day, $0.value) }, uniquingKeysWith: { _, l in l })
        if let also {
            for r in await repo.exploreSeries(key: key, source: also, days: days) { map[r.day] = r.value }
        }
        // Blood Oxygen: add the strap's nightly estimate for the nights that have no calibrated reading (experiment on).
        if key == "spo2", source == "my-whoop", PuffinExperiment.spo2CandidateDisplayEnabled {
            for p in await repo.exploreSeries(key: "spo2_candidate", source: source, days: days) where map[p.day] == nil { map[p.day] = p.value }
        }
        byDay = map
        loaded = true
    }

    /// Slots for the last `days` calendar days ending today.
    func window(_ days: Int) -> [(date: Date, value: Double?)] {
        let cal = Calendar.current
        let today = Date()
        return (0..<days).reversed().map { i in
            let d = cal.date(byAdding: .day, value: -i, to: today) ?? today
            return (d, byDay[Repository.localDayKey(d)])
        }
    }

    /// Slots for `days` calendar days ending `endingDaysAgo` days before today (0 = the window that ends today).
    func window(_ days: Int, endingDaysAgo: Int) -> [(date: Date, value: Double?)] {
        let cal = Calendar.current
        let today = Date()
        return (0..<days).reversed().map { i in
            let d = cal.date(byAdding: .day, value: -(i + endingDaysAgo), to: today) ?? today
            return (d, byDay[Repository.localDayKey(d)])
        }
    }

    func readings(_ days: Int, endingDaysAgo: Int) -> [(date: Date, value: Double)] {
        window(days, endingDaysAgo: endingDaysAgo).compactMap { s in s.value.map { (s.date, $0) } }
    }

    /// Real readings in the last `days` days, oldest first (days without a reading are left out).
    func readings(_ days: Int) -> [(date: Date, value: Double)] {
        window(days).compactMap { s in s.value.map { (s.date, $0) } }
    }

    var latest: (day: String, value: Double)? {
        guard let k = byDay.keys.sorted().last, let v = byDay[k] else { return nil }
        return (k, v)
    }

    /// Mean of the readings in the last `days` days, leaving out the latest reading itself.
    func average(days: Int) -> Double? {
        let latestKey = latest?.day
        let v = window(days + 1).compactMap { s -> Double? in
            guard let val = s.value, Repository.localDayKey(s.date) != latestKey else { return nil }
            return val
        }
        return v.count >= 3 ? v.reduce(0, +) / Double(v.count) : nil
    }

    /// The usual range read from the last 30 readings before the latest one (`VitalRange`): the median as `mean`, the half-width of the range as `sd`
    /// (two standard deviations read from the median absolute deviation, wider while there are few nights), and the extremes. Nil under seven nights.
    var band: (mean: Double, sd: Double, lo: Double, hi: Double)? {
        let v = byDay.keys.sorted().dropLast().compactMap { byDay[$0] }
        guard let b = VitalRange.band(history: v) else { return nil }
        return (b.centre, b.spread, b.lo, b.hi)
    }

    /// Nights with a reading, the count the range and its stages go by.
    var nights: Int { byDay.count }

    /// Whether a reading sits in the usual range, above it or below it; nil while there is no range yet. `floor` is the smallest spread worth
    /// noticing, so the Vital signs tiles, the Health card and the Today tile all judge by the one rule.
    func verdict(_ value: Double, floor: Double) -> VitalRange.Verdict? {
        let v = byDay.keys.sorted().dropLast().compactMap { byDay[$0] }
        return VitalRange.band(history: v).map { VitalRange.verdict(value, in: $0, floor: floor) }
    }

    /// Whether a reading counts as normal, by the one rule every vital-sign surface shares (the Today card and tile and the detail page): inside
    /// the usual range, or outside it on the side that is good news (`aboveIsGood` for HRV, `belowIsGood` for resting heart rate and breathing).
    /// Nil while there is no range yet.
    func isTypical(_ value: Double, floor: Double, aboveIsGood: Bool = false, belowIsGood: Bool = false) -> Bool? {
        verdict(value, floor: floor).map { v in
            switch v { case .inRange: return true; case .above: return aboveIsGood; case .below: return belowIsGood }
        }
    }

    /// Skin temperature as the rise or fall from the person's own level, in degrees. `Repository.exploreSeries` hands it over that way already, so
    /// a stored value of 20 or more (an absolute temperature that slipped through) is left out.
    func skinDeviation(_ value: Double) -> Double? { abs(value) < 20 ? value : nil }

    /// The earlier nights' deviations, which the range and the verdict are read from.
    private var skinHistory: [Double] {
        byDay.keys.sorted().dropLast().compactMap { byDay[$0] }.compactMap(skinDeviation)
    }

    /// Skin temperature against the person's own nights, judged like the other vitals but never tighter than `VitalRange.skinTempFloor`.
    func skinVerdict(_ value: Double) -> VitalRange.Verdict? {
        guard let d = skinDeviation(value) else { return nil }
        return VitalRange.band(history: skinHistory).map { VitalRange.verdict(d, in: $0, floor: VitalRange.skinTempFloor) }
    }

    /// The range that verdict uses, as bounds (centre ± half-width, at least `skinTempFloor`), in degrees of deviation.
    var skinRange: ClosedRange<Double>? {
        guard let b = VitalRange.band(history: skinHistory) else { return nil }
        let w = max(b.spread, VitalRange.skinTempFloor)
        return (b.centre - w)...(b.centre + w)
    }

    /// The typical range shaded behind a chart: the median of the last 30 readings plus and minus the range's half-width (two standard deviations). It is the line the In range / Above range
    /// chip is judged by, so a reading outside the shading always carries that chip and one inside it never does.
    var typicalRange: ClosedRange<Double>? { band.map { ($0.mean - $0.sd)...($0.mean + $0.sd) } }

    /// Mean of the last 30 days that have a value, excluding the latest one.
    var baseline: Double? {
        let keys = byDay.keys.sorted().dropLast().suffix(30)
        let v = keys.compactMap { byDay[$0] }
        return v.isEmpty ? nil : v.reduce(0, +) / Double(v.count)
    }
}
#endif

#if os(iOS)
/// A dashed horizontal line, the mark of a target on a chart.
struct NunaTargetLine: View {
    var color: Color = NunaPalette.textPrimary.opacity(0.75)
    var body: some View {
        GeometryReader { geo in
            Path { p in p.move(to: CGPoint(x: 0, y: geo.size.height / 2)); p.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height / 2)) }
                .stroke(color, style: StrokeStyle(lineWidth: 1.5, lineCap: .round, dash: [5, 4]))
        }
        .accessibilityHidden(true)
    }
}
#endif
