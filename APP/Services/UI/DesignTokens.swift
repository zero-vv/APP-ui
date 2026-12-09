import SwiftUI
import UIKit

/// Shared layout, type and motion tokens.
///
/// The app ships many colour presets and glass skins, so the tokens here only
/// describe the parts that must feel the same in every preset: rhythm, weight
/// and timing. Keep values on the 4pt grid and pick the nearest step instead of
/// introducing a one-off.
///
/// These are base radii: the user can scale every corner in Settings, so call
/// sites wrap them in `AppCorner.r(_:)` the way the rest of the app does.
enum Radius {
    /// Small chips, badges and inline tags.
    static let xs: CGFloat = 6
    /// Controls that sit inside a card (segmented items, mini buttons).
    static let sm: CGFloat = 8
    /// Standard control height corners (buttons, fields, search bar).
    static let control: CGFloat = 10
    /// Cards and list rows.
    static let md: CGFloat = 12
    /// Sheets, large cards and panels.
    static let lg: CGFloat = 16
    /// Hero surfaces (details header, floating terminal).
    static let xl: CGFloat = 20

    /// An inner corner must always be tighter than the surface that holds it.
    static func inner(_ outer: CGFloat, inset: CGFloat) -> CGFloat {
        max(4, outer - inset)
    }
}

enum AppType {
    /// Mono readouts, keycaps and dense meta ("1.2.3 · 84 MB").
    static let micro: CGFloat = 10
    /// Section captions and supporting meta.
    static let caption: CGFloat = 11
    /// Row subtitles and secondary labels.
    static let footnote: CGFloat = 12
    /// Default interface text.
    static let body: CGFloat = 13
    /// Emphasised rows, card titles.
    static let callout: CGFloat = 15
    /// Screen titles and primary numbers.
    static let title: CGFloat = 17
    /// The one large figure or the hero title.
    static let headline: CGFloat = 22
}

enum Motion {
    /// Press feedback. Short enough to feel like a response, not an animation.
    static let press = Animation.easeOut(duration: 0.12)
    /// Hover-like colour and surface swaps.
    static let quick = Animation.easeOut(duration: 0.18)
    /// Everything that moves by default.
    static let base = Animation.easeOut(duration: 0.26)
    /// Entrances and sheets.
    static let enter = Animation.easeOut(duration: 0.32)

    /// One curve for the whole app. Use `Motion.standard()` instead of new springs.
    static func standard(_ duration: Double = 0.26) -> Animation {
        .easeOut(duration: duration)
    }
}

enum Hairline {
    /// Borders are hairlines on every surface step.
    static let width: CGFloat = 0.6
    /// Rims and separators use the text colour at this opacity.
    static let opacity: Double = 0.08
}
