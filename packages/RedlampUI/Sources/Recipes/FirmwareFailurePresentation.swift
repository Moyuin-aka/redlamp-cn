#if !REDLAMP_APP_STORE
    import Foundation
    import RedlampEngineAPI
    import RedlampRecipes

    extension FirmwareModelHost.Failure {
        var localizedMessage: String {
            switch self {
            case .withdrawn: String(
                    localized: "The model has been withdrawn.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case .unreachable: String(
                    localized: "Redlamp couldn't reach the model's files; turn this off and on to try again.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case .notThisBuild: String(
                    localized: "This build can't open the hosted model.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case .unopenable: String(
                    localized: "The model's file couldn't be opened.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
    }

    extension FirmwareFilmModel.LoadError {
        var localizedMessage: String {
            switch self {
            case let .missing(file): String(
                    localized: "the model folder has no \(file)",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .unsupported(what): String(
                    localized: "the port doesn't apply \(what)",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .invalid(what): String(
                    localized: "the model's \(what) can't be read",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
    }

    extension FirmwareSimulation {
        var localizedName: String {
            switch self {
            case .acros, .realaAce: name
            default: auxiliaryText(name)
            }
        }
    }

    enum FirmwarePresentation {
        static func simulation(forRecipeID id: String) -> FirmwareSimulation? {
            guard id.hasPrefix(RecipeLibrary.firmwareIDPrefix) else { return nil }
            return FirmwareSimulation(rawValue: String(id.dropFirst(RecipeLibrary.firmwareIDPrefix.count)))
        }

        static func name(of reference: BaseLookReference) -> String? {
            guard let settings = FirmwareLook.settings(for: reference),
                  FirmwareLook.name(settings) == reference.name else { return nil }
            return String(
                localized: "\(settings.simulation.localizedName) · Firmware Model",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }

        static func summary(of recipe: Recipe) -> String? {
            guard let simulation = simulation(forRecipeID: recipe.id),
                  recipe.summary == "The firmware model's \(simulation.name) at its neutral settings."
            else { return nil }
            return String(
                localized: "The firmware model's \(simulation.localizedName) at its neutral settings.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
    }
#endif
