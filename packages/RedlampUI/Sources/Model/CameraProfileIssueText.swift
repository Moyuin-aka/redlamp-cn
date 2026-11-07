import Foundation

/// CameraProfileLibrary returns canonical diagnostics. Only its known explanatory wrappers are translated here.
enum CameraProfileIssueText {
    static func localized(_ canonical: String) -> String {
        let prefixes = ["has a table Redlamp can't read: ", "isn't a profile Redlamp can read: "]
        for prefix in prefixes where canonical.hasPrefix(prefix) {
            let detail = String(canonical.dropFirst(prefix.count))
            return prefix == prefixes[0] ? String(
                localized: "has a table Redlamp can't read: \(detail)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "isn't a profile Redlamp can read: \(detail)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if canonical.hasPrefix("names a "), canonical.hasSuffix(" that isn't in the file") {
            let name = String(canonical.dropFirst(8).dropLast(23))
            return String(
                localized: "names a \(name) that isn't in the file",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        let known = [
            "can't be read",
            "isn't a camera profile",
            "isn't a camera profile Redlamp can read",
            "isn't an XMP file",
            "is a preset, not a profile",
            "needs the photo's own color tables, which only Camera Raw reads",
            "has no table or curve Redlamp can render",
        ]
        return known.contains(canonical) ? auxiliaryText(canonical) : canonical
    }
}
