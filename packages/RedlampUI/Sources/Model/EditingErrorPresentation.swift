import Foundation
import RedlampEngineAPI
import RedlampLibrary

/// Typed app errors project only at presentation boundaries; transport/diagnostic descriptions stay canonical.
func localizedEditingError(_ error: any Error, preserving fallback: String? = nil) -> String {
    if let error = error as? EngineError {
        return error.localizedMessage
    }
    if let error = error as? MaskComputationError {
        return error.localizedMessage
    }
    if let error = error as? ApplePhotosOriginals.Failure {
        return error.localizedMessage
    }
    return fallback ?? error.localizedDescription
}

extension EngineError {
    var localizedMessage: String {
        switch self {
        case .noImageOpen: return String(
                localized: "No image is open.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .imageChanged: return String(
                localized: "Another photo was opened before this one could be rendered.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .unsupportedFile(name): return String(
                localized: "\(name) is not a supported image.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .decodeFailed(reason): return String(
                localized: "The image could not be decoded: \(reason)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .notSupportedYet(formats, _):
            let named = formats == "JPEG XL mosaic DNGs" ? String(
                localized: "JPEG XL mosaic DNGs",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ) : formats
            return String(
                localized: "\(named) aren't supported yet.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .gpuUnavailable: return String(
                localized: "No Metal GPU is available.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .renderFailed(reason): return String(
                localized: "Rendering failed: \(reason)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .generativeFillUnavailable(reason):
            switch reason {
            case "This build has no generative model.": return String(
                    localized: "This build has no generative model.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case "Generative fill's model isn't published yet.": return String(
                    localized: "Generative fill's model isn't published yet.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            default: return reason
            }
        }
    }
}

extension ApplePhotosOriginals.Failure {
    var localizedMessage: String {
        switch self {
        case .offline: String(
                localized: "iCloud can't be reached: this photo's original isn't on this Mac",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .notInPhotos: String(
                localized: "Apple Photos no longer has this photo",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .noAccess: String(
                localized: "Redlamp isn't allowed to read Photos",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case let .failed(message): message
        }
    }
}
