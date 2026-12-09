import Foundation
import RedlampLibrary

extension LightroomCatalogError {
    var localizedMessage: String {
        switch self {
        case let .noSuchFile(path):
            String(localized: "There's no catalog at \(path)", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case let .openInLightroom(path):
            String(
                localized: "Lightroom Classic has \((path as NSString).lastPathComponent) open: quit Lightroom, or choose a copy of the catalog",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .notACatalog(path):
            String(
                localized: "\((path as NSString).lastPathComponent) isn't a Lightroom Classic catalog",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .unreadable(path, why):
            String(
                localized: "\((path as NSString).lastPathComponent) can't be read: \(why)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
    }
}
