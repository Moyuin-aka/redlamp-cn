import Foundation

/// Presentation for known built-in UI choices. User-authored names are not passed here.
func auxiliaryText(_ canonical: String) -> String {
    RedlampLocalization.bundle.localizedString(forKey: canonical, value: canonical, table: "Auxiliary")
}
