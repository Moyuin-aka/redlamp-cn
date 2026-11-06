import Foundation

/// Used only at presentation sites for built-in labels, never for persisted or user-authored text.
func developText(_ value: String) -> String {
    RedlampLocalization.bundle.localizedString(forKey: value, value: value, table: "Develop")
}
