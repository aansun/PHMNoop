#if os(iOS)
import SwiftUI
import StrandDesign

/// Where a page's content sits against the top of its scroll view.
private struct NunaScrollTopKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) { value = nextValue() }
}

extension View {
    /// Marks the content of a scroll view whose coordinate space is `space`, so that its scroll offset can be read (see `nunaScrollOffset`).
    func nunaReportsScroll(in space: String) -> some View {
        background(GeometryReader { Color.clear.preference(key: NunaScrollTopKey.self, value: $0.frame(in: .named(space)).minY) })
    }

    /// Reads how far the content marked by `nunaReportsScroll` has scrolled (0 at rest, negative once it moved up). Goes on the scroll view itself.
    @ViewBuilder func nunaScrollOffset(_ offset: Binding<CGFloat>) -> some View {
        if #available(iOS 18.0, *) {
            // The scroll view reports its own offset; the measured frame below does not follow a scroll on current systems.
            onScrollGeometryChange(for: CGFloat.self) { -($0.contentOffset.y + $0.contentInsets.top) } action: { _, new in offset.wrappedValue = new }
        } else {
            onPreferenceChange(NunaScrollTopKey.self) { offset.wrappedValue = $0 }
        }
    }
}

/// The ground of a bar laid over a photo: nothing while the photo is behind it, then the screen's own ground and a hairline once the content has
/// scrolled up under it, so the bar's words never sit on the text that passes beneath.
struct NunaBarGround: View {
    /// The content's scroll offset: 0 at rest, negative once it moved up.
    let offset: CGFloat

    var body: some View {
        let shown = min(max((-offset - 110) / 70, 0), 1)
        NunaBackdrop(top: true).opacity(shown)
            .overlay(alignment: .bottom) { Rectangle().fill(NunaPalette.hairline).frame(height: 1).opacity(shown) }
    }
}
#endif
