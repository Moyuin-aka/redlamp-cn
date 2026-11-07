import Foundation
import RedlampEngineAPI

extension CameraProfileLook {
    var localizedSummary: String {
        guard let presentation else { return summary }
        var canonical: String
        var shown: String
        switch presentation {
        case let .cameraProfile(isAdobe, camera, folder, policy):
            let whose = isAdobe ? "Adobe's camera profile" : "A camera profile"
            canonical = "\(whose) for the \(camera), read from \(folder)."
            shown = isAdobe ? String(
                localized: "Adobe's camera profile for the \(camera), read from \(folder).",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "A camera profile for the \(camera), read from \(folder).",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
            let policies = [
                "allows copying",
                "may be embedded where it's used",
                "is never to be embedded",
                "has no restrictions",
            ]
            if let policy, policies.indices.contains(policy) {
                canonical += " Its embed policy \(policies[policy]); Redlamp never copies or embeds it."
                let descriptions = [
                    String(localized: "allows copying", table: "Develop", bundle: RedlampLocalization.bundle),
                    String(
                        localized: "may be embedded where it's used",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                    String(localized: "is never to be embedded", table: "Develop", bundle: RedlampLocalization.bundle),
                    String(localized: "has no restrictions", table: "Develop", bundle: RedlampLocalization.bundle),
                ]
                shown += String(
                    localized: " Its embed policy \(descriptions[policy]); Redlamp never copies or embeds it.",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
        case let .look(isAdobe, base, folder, leftOut):
            let whose = isAdobe ? "Adobe's look" : "A look"
            canonical = "\(whose) over the camera's \(base), read from \(folder)."
            shown = isAdobe ? String(
                localized: "Adobe's look over the camera's \(base), read from \(folder).",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "A look over the camera's \(base), read from \(folder).",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
            if !leftOut.isEmpty {
                let values = leftOut.joined(separator: ", ")
                canonical += " Redlamp leaves out what it sets besides its tables: \(values)."
                shown += String(
                    localized: " Redlamp leaves out what it sets besides its tables: \(values).",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
        return canonical == summary ? shown : summary
    }
}
