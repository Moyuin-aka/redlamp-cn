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

public extension RedlampLocalization {
    /// Export policies and built-in presets keep their canonical encoded names.
    static func exportTitle(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "Export")
    }
}

public extension RedlampLocalization {
    /// Screen summaries use canonical built-in unit names, never filenames or user text.
    static func libraryCount(_ value: Int, _ noun: String, plural: String? = nil) -> String {
        let canonical = value == 1 ? noun : (plural ?? noun + "s")
        let unit = bundle.localizedString(forKey: canonical, value: canonical, table: "LibraryUI")
        return String(localized: "\(value.formatted()) \(unit)", table: "LibraryUI", bundle: bundle)
    }
}

public extension RedlampLocalization {
    /// Callers supply a known built-in label, keeping custom labels and stored names separate.
    static func libraryTitle(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "LibraryUI")
    }
}
