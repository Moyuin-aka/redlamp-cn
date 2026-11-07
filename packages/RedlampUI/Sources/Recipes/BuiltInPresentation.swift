import Foundation
import RedlampEngineAPI
import RedlampRecipes

private enum BuiltInPresentation {
    static let recipes = BuiltInRecipes.all.reduce(into: [String: Recipe]()) { $0[$1.id] = $1 }
    static let looks = BuiltInBaseLooks.all.reduce(into: [String: BaseLookPackage]()) {
        $0["\($1.id)@\($1.version)"] = $1
    }

    static func text(_ canonical: String) -> String {
        RedlampLocalization.bundle.localizedString(forKey: canonical, value: canonical, table: "BuiltIns")
    }
}

public extension Recipe {
    var localizedName: String {
        if BuiltInPresentation.recipes[id]?.name == name {
            return BuiltInPresentation.text(name)
        }
        #if !REDLAMP_APP_STORE
            if let simulation = FirmwarePresentation.simulation(forRecipeID: id), simulation.name == name {
                return simulation.localizedName
            }
        #endif
        return name
    }

    var localizedSummary: String? {
        if let summary, BuiltInPresentation.recipes[id]?.summary == summary {
            return BuiltInPresentation.text(summary)
        }
        #if !REDLAMP_APP_STORE
            if let shown = FirmwarePresentation.summary(of: self) {
                return shown
            }
        #endif
        return summary
    }
}

public extension BaseLookReference {
    func localizedSummary(_ supplied: String?) -> String? {
        if let supplied, BuiltInPresentation.looks["\(id)@\(version)"]?.summary == supplied {
            return BuiltInPresentation.text(supplied)
        }
        #if !REDLAMP_APP_STORE
            if FirmwareLook.settings(for: self) != nil,
               supplied == "Baked from the firmware model, an experiment; it stays on this Mac" {
                return String(
                    localized: "Baked from the firmware model, an experiment; it stays on this Mac",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        #endif
        return supplied
    }

    var localizedName: String {
        if BuiltInPresentation.looks["\(id)@\(version)"]?.name == name {
            return BuiltInPresentation.text(name)
        }
        #if !REDLAMP_APP_STORE
            if let shown = FirmwarePresentation.name(of: self) {
                return shown
            }
        #endif
        return name
    }
}

public extension BaseLookPackage {
    var localizedName: String {
        reference.localizedName
    }

    var localizedSummary: String? {
        reference.localizedSummary(summary)
    }
}

extension MaskEffect {
    var localizedName: String {
        guard Self.builtIn.contains(where: { $0.id == id && $0.name == name }) else { return name }
        return BuiltInPresentation.text(name)
    }
}

extension MaskPreset {
    var localizedName: String {
        guard Self.builtIn.contains(where: { $0.id == id && $0.name == name }) else { return name }
        return BuiltInPresentation.text(name)
    }
}

extension FilmLookDefinition {
    var localizedName: String {
        guard FilmLookCatalog.looks.contains(where: { $0.id == id && $0.name == name }) else { return name }
        return BuiltInPresentation.text(name)
    }

    var localizedSummary: String {
        guard FilmLookCatalog.looks.contains(where: { $0.id == id && $0.summary == summary }) else { return summary }
        return BuiltInPresentation.text(summary)
    }

    var localizedFormat: String {
        guard FilmLookCatalog.looks.contains(where: { $0.id == id && $0.format == format }) else { return format }
        return BuiltInPresentation.text(format)
    }
}

func localizedRecipeSectionName(_ canonical: String, recipes: [Recipe]) -> String {
    if ["Favorites", "My Recipes", "Installed"].contains(canonical) {
        return auxiliaryText(canonical)
    }
    guard !recipes.isEmpty, recipes.allSatisfy({
        BuiltInPresentation.recipes[$0.id]?.group == canonical && $0.group == canonical
    }) else { return canonical }
    return auxiliaryText(canonical)
}

func localizedCameraProfileSectionName(_ canonical: String, looks: [CameraProfileLook]) -> String {
    guard ["Adobe Raw", "Camera Matching", "Your Profiles"].contains(canonical), !looks.isEmpty,
          looks.allSatisfy({ look in
              switch look.group {
              case .adobeRaw, .cameraMatching, .own(nil): true
              case .creative, .own(.some): false
              }
          }) else { return canonical }
    return auxiliaryText(canonical)
}
