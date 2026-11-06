import Foundation

/// Presentation for known built-in UI choices. User-authored names are not passed here.
func auxiliaryText(_ canonical: String) -> String {
    RedlampLocalization.bundle.localizedString(forKey: canonical, value: canonical, table: "Auxiliary")
}

/// Only the app's closed set of save/sidecar reasons is translated; provider error descriptions pass through.
func localizedDiagnosticReason(_ canonical: String) -> String {
    let known: Set<String> = [
        "a newer version of Redlamp changed it since it opened",
        "its edit file changed and is damaged",
        "its edit file changed and can't be read",
        "it now has settings this version doesn't know",
        "a newer version of Redlamp edited it",
        "its edit file is damaged",
        "its edit can't be read",
        "it has settings this version doesn't know",
        "permission denied",
        "the disk is read-only",
        "the disk is full",
        "its folder can't be found",
        "its sidecar is damaged",
        "its sidecar can't be read",
        "its edit is damaged",
    ]
    return known.contains(canonical) ? auxiliaryText(canonical) : canonical
}
