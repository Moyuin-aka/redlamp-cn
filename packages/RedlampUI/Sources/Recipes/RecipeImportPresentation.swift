import Foundation
import RedlampRecipes

extension RecipeImportSummary {
    var localizedHeadline: String {
        guard !imported.isEmpty else { return String(
            localized: "Nothing was imported",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        ) }
        let presets = imported.filter { $0.report != nil }.count
        if presets == imported.count {
            return presets == 1 ? String(
                localized: "Imported 1 Lightroom preset",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "Imported \(String(presets)) Lightroom presets",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if presets == 0 {
            return imported.count == 1 ? String(
                localized: "Imported 1 recipe",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "Imported \(String(imported.count)) recipes",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        return String(
            localized: "Imported \(String(imported.count)) recipes, \(String(presets)) of them from Lightroom presets",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
    }

    var localizedPlacement: String? {
        let recipeLists = ListFormatter.localizedString(byJoining: lists)
        let lookLists = ListFormatter.localizedString(byJoining: lookFolders)
        if !lists.isEmpty, !lookFolders.isEmpty {
            return String(
                localized: "In the Recipes panel under \(recipeLists), and the Base Looks panel under \(lookLists)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if !lists.isEmpty {
            return String(
                localized: "In the Recipes panel under \(recipeLists)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if !lookFolders.isEmpty {
            return String(
                localized: "In the Base Looks panel under \(lookLists)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        return nil
    }

    var localizedFailureTitle: String {
        if imported.isEmpty {
            return String(
                localized: "Nothing was imported",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        return failures.count == 1 ? String(
            localized: "A file couldn't be imported",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        ) : String(localized: "Some files couldn't be imported", table: "Auxiliary", bundle: RedlampLocalization.bundle)
    }
}

extension LightroomImportReport {
    var localizedTally: String {
        let parts = Outcome.allCases.compactMap { outcome -> String? in
            let count = entries(outcome).count
            guard count > 0 else { return nil }
            switch outcome {
            case .mapped: return String(
                    localized: "\(String(count)) mapped",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case .approximated: return String(
                    localized: "\(String(count)) approximated",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case .ignored: return String(
                    localized: "\(String(count)) ignored",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
        return parts
            .isEmpty ? String(localized: "No settings", table: "Auxiliary", bundle: RedlampLocalization.bundle) : parts
            .joined(separator: ", ")
    }
}
