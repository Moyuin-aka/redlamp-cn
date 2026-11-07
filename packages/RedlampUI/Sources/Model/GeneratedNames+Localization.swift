import Foundation

extension GeneratedNames {
    static var maskPrefix: String {
        String(
            localized: "generated.maskPrefix",
            defaultValue: "Mask ",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
    }

    static var versionPrefix: String {
        String(
            localized: "generated.versionPrefix",
            defaultValue: "Copy ",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
    }
}
