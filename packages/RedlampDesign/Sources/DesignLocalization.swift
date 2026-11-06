import Foundation

/// The shared controls carry their own strings without depending on the UI framework.
public enum DesignLocalization {
    public static let bundle = Bundle(for: BundleToken.self)

    public static func text(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "Design")
    }

    private final class BundleToken: NSObject {}
}
