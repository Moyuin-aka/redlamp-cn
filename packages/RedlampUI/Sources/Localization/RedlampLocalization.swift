import Foundation

/// UI resources belong to the framework, including when it is hosted by the harness or tests.
public enum RedlampLocalization {
    public static let bundle = Bundle(for: BundleToken.self)

    private final class BundleToken: NSObject {}
}

public extension RedlampLocalization {
    /// Only canonical built-in enum labels enter this lookup; user-authored names bypass it.
    static func shellTitle(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "Shell")
    }
}
