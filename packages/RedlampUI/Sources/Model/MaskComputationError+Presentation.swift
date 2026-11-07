import Foundation
import RedlampEngineAPI

extension MaskComputationError {
    /// The engine's description stays canonical for diagnostics.
    var localizedMessage: String {
        switch self {
        case let .unsupported(kind):
            String(
                localized: "\(developText(kind.name)) masks aren't available on this device yet.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .nothingFound(.people):
            String(
                localized: "No people were found in this photo.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .nothingFound(.objects):
            String(
                localized: "Nothing was found to select there.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .nothingFound(kind):
            String(
                localized: "No \(developText(kind.name).lowercased()) was found in this photo.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .partNotFound(name, plural):
            plural ? String(
                localized: "No \(Self.localizedPart(name).lowercased()) were found in this photo.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "No \(Self.localizedPart(name).lowercased()) was found in this photo.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .needsHairMatte:
            String(
                localized: "Hair masks need a photo with its own hair matte, such as an iPhone portrait.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .needsSAM3(part):
            String(
                localized: "\(developText(part.name)) masks need the SAM 3 evaluation model.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    private static func localizedPart(_ name: String) -> String {
        let known = PersonPart.allCases.contains { $0.name == name }
            || LandscapeClass.allCases.contains { $0.name == name }
        return known ? developText(name) : name
    }
}
