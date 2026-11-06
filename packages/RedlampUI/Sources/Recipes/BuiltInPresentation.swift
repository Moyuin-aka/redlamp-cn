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
        guard BuiltInPresentation.recipes[id]?.name == name else { return name }
        return BuiltInPresentation.text(name)
    }

    var localizedSummary: String? {
        guard let summary, BuiltInPresentation.recipes[id]?.summary == summary else { return summary }
        return BuiltInPresentation.text(summary)
    }
}

public extension BaseLookReference {
    var localizedName: String {
        guard BuiltInPresentation.looks["\(id)@\(version)"]?.name == name else { return name }
        return BuiltInPresentation.text(name)
    }
}

public extension BaseLookPackage {
    var localizedName: String { reference.localizedName }

    var localizedSummary: String? {
        guard let summary, BuiltInPresentation.looks["\(id)@\(version)"]?.summary == summary else { return summary }
        return BuiltInPresentation.text(summary)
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
