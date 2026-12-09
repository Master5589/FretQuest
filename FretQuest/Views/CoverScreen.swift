import SwiftUI

extension EnvironmentValues {
    /// Closes the cover this view is inside, fading back to the map.
    @Entry var closeCover: () -> Void = {}
    /// When true, a fretboard grows to fill the height it is offered instead of using its standard size.
    @Entry var fretboardFills = false
}

/// A full-screen page over the map: a stage or the Pedal Lab.
///
/// Opening, the background fades in over the map, then the page fades in on
/// top of it. Closing runs the same steps backwards, so the map is never
/// swapped out in a jump.
struct CoverScreen<Content: View>: View {
    let theme: Theme
    let onDismiss: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var backdrop = false
    @State private var shown = false
    @State private var closing = false

    var body: some View {
        ZStack {
            ThemeBackground(theme: theme)
                .opacity(backdrop ? 1 : 0)
            if shown {
                content()
                    .transition(.opacity.combined(with: .scale(scale: 0.97)))
            }
        }
        .environment(\.closeCover, close)
        .task {
            withAnimation(.easeOut(duration: 0.2)) { backdrop = true }
            try? await Task.sleep(for: .seconds(0.15))
            withAnimation(.easeOut(duration: 0.3)) { shown = true }
        }
    }

    private func close() {
        guard !closing else { return }
        closing = true
        withAnimation(.easeIn(duration: 0.18)) { shown = false }
        Task {
            try? await Task.sleep(for: .seconds(0.18))
            withAnimation(.easeOut(duration: 0.3)) { onDismiss() }
        }
    }
}
