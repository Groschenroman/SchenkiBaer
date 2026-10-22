import SwiftUI
import UIKit

/// The app uses the rounded system font. SwiftUI's `.fontDesign(.rounded)` doesn't reach navigation bar
/// titles, so they get it through UIKit.
enum Typography {
    static func useRoundedNavigationTitles() {
        let appearance = UINavigationBar.appearance()
        appearance.largeTitleTextAttributes = [.font: rounded(size: 34, weight: .bold, style: .largeTitle, maximumSize: 48)]
        appearance.titleTextAttributes = [.font: rounded(size: 17, weight: .semibold, style: .headline, maximumSize: 28)]
    }

    /// A rounded font that grows with the text size setting, up to `maximumSize` so titles still fit the bar.
    private static func rounded(size: CGFloat, weight: UIFont.Weight, style: UIFont.TextStyle, maximumSize: CGFloat) -> UIFont {
        let system = UIFont.systemFont(ofSize: size, weight: weight)
        let font = system.fontDescriptor.withDesign(.rounded).map { UIFont(descriptor: $0, size: size) } ?? system
        return UIFontMetrics(forTextStyle: style).scaledFont(for: font, maximumPointSize: maximumSize)
    }
}
