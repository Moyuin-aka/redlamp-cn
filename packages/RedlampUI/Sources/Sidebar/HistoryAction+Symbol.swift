import Foundation
import RedlampDocument
import RedlampEngineAPI

extension HistoryAction {
    /// The icon beside a step in the History panel: a slider's panel glyph, a mask's type, or
    /// the operation's own.
    var symbol: String {
        switch self {
        case .open: "photo"
        case .clear: "clock.badge.xmark"
        case .restore: "clock.arrow.circlepath"
        case let .adjustment(parameter):
            PanelID.allCases.first { $0.parameters.contains(parameter) }?.symbol
                ?? (EditRecipe.geometryParameters.contains(parameter) ? "crop.rotate" : "slider.horizontal.3")
        case .reset: "arrow.counterclockwise"
        case .auto: "wand.and.rays"
        case .treatment: "circle.lefthalf.filled"
        case .baseLook: "camera.filters"
        case .whiteBalance: "thermometer.medium"
        case .toneCurve: PanelID.toneCurve.symbol
        case .recipe: "wand.and.stars"
        case .snapshot: "camera.viewfinder"
        case .paste: "doc.on.clipboard"
        case .crop: "crop"
        case .rotate: "rotate.right"
        case .flip: "arrow.left.and.right.righttriangle.left.righttriangle.right"
        case .straighten: "level"
        case .upright: "perspective"
        case let .mask(kind): kind?.symbol ?? EditTool.masking.symbol
        case .retouch: EditTool.heal.symbol
        case .edit: "slider.horizontal.3"
        }
    }
}

extension HistorySession {
    /// When the session started, as the History panel titles it: "Yesterday at 18:40".
    @MainActor var title: String {
        Self.titleFormatter.string(from: started)
    }

    @MainActor private static let titleFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.doesRelativeDateFormatting = true
        return formatter
    }()
}

public extension HistoryStep {
    var localizedTitle: String {
        if let known = localizedKnownTitle {
            return known
        }
        if Self.builtInTitles.contains(title) {
            return developText(title)
        }
        switch action {
        case let .adjustment(parameter) where title == parameter.displayName:
            return parameter.localizedDisplayName
        default:
            return title
        }
    }

    private static let builtInTitles: Set<String> = [
        "Opened",
        "History Cleared",
        "Restored",
        "Firmware Model",
        "Keyline Color",
        "Border Color",
        "Move Frame to Border",
        "Delete Point Color Swatch",
        "Add Point Color Swatch",
        "Pick Point Color",
        "Convert Again",
        "Calibrate from Target",
        "Update Calibration",
        "New Mask",
        "Reorder Masks",
        "Rename Mask",
        "Show All Masks",
        "Delete All Masks",
        "Lens Profile",
        "Recipe",
        "Recipe Amount",
        "Base Look",
        "Base Look Amount",
        "Brush Stroke",
        "Constrain to Image",
        "Edit from Another Mac",
        "Edit",
        "Process Version",
        "Reset",
        "Treatment",
        "White Balance",
        "White Balance Selector",
        "Auto Settings",
        "Snapshot",
        "Crop",
        "New Landscape Masks",
        "Remove Everything Found",
        "Remove Dust",
        "Delete Spot",
        "Delete All Spots",
        "Update AI Masks",
        "Swap Crop Orientation",
        "Crop Aspect",
        "Rotate Right",
        "Rotate Left",
        "Flip Horizontal",
        "Flip Vertical",
        "Straighten",
        "Guided Upright",
        "Upright",
        "Reset Crop",
    ]

    private var localizedKnownTitle: String? {
        if case .adjustment(.borderStyle) = action,
           let style = BorderStyle.allCases.first(where: { title == "Border: " + $0.name }) {
            return String(
                localized: "Border: \(developText(style.name))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        if case .adjustment(.borderShape) = action,
           let shape = BorderShape.allCases.first(where: { title == "Border Shape: " + $0.name }) {
            return String(
                localized: "Border Shape: \(developText(shape.name))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        if case .toneCurve = action,
           let channel = CurveChannel.allCases.first(where: { $0.curveTitle == title }) {
            return channel == .rgb ? developText("Point Curve")
                : String(
                    localized: "\(developText(channel.name)) Curve",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
        }
        if case .adjustment(.borderOrientation) = action,
           let orientation = BorderOrientation.allCases.first(where: { title == "Border Orientation: " + $0.name }) {
            return String(
                localized: "Border Orientation: \(Self.localizedOrientation(orientation))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        if case .reset = action, title.hasPrefix("Reset ") {
            let name = String(title.dropFirst(6))
            if recipe.masks.contains(where: { $0.name == name }) {
                return String(localized: "Reset \(name)", table: "Develop", bundle: RedlampLocalization.bundle)
            }
            let groups: Set = [
                "Tone",
                "Presence",
                "Sharpening",
                "Noise Reduction",
                "Profile",
                "Defringe",
                "Manual",
                "Post-Crop Vignetting",
                "Grain",
                "Halation",
                "Bloom",
                "Light Leak",
                "Dust & Scratches",
                "Camera Recipe",
                "Shadows",
                "Red Primary",
                "Green Primary",
                "Blue Primary",
                "Region",
                "Point Color",
            ]
            if groups.contains(name) {
                return String(
                    localized: "Reset \(developText(name))",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            if let panel = PanelID.allCases.first(where: { $0.title == name }) {
                return String(
                    localized: "Reset \(developText(panel.title))",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            if let parameter = ParameterID.allCases.first(where: { $0.displayName == name }) {
                return String(
                    localized: "Reset \(parameter.localizedDisplayName)",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
        if case .mask = action {
            if title.hasPrefix("Duplicate and Invert ") {
                let name = String(title.dropFirst("Duplicate and Invert ".count))
                let inverted = recipe.masks.contains { $0.name == name }
                let plain = recipe.masks.contains { $0.name == "and Invert " + name }
                if inverted, plain {
                    return nil
                }
                if inverted {
                    return String(
                        localized: "Duplicate and Invert \(name)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
            }
            if title.hasPrefix("Show Only ") {
                let name = String(title.dropFirst("Show Only ".count))
                let alone = recipe.masks.contains { $0.name == name }
                let shown = recipe.masks.contains { $0.name == "Only " + name }
                if alone, shown {
                    return nil
                }
                if alone {
                    return String(localized: "Show Only \(name)", table: "Develop", bundle: RedlampLocalization.bundle)
                }
            }
            let names = MaskKind.allCases.map(\.name) + PersonPart.allCases.map(\.name)
                + LandscapeClass.allCases.map(\.name)
            for name in names {
                if title == "New " + name {
                    return String(
                        localized: "New \(developText(name))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "New " + name + " Masks" {
                    return String(
                        localized: "New \(developText(name)) Masks",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Add " + name {
                    return String(
                        localized: "Add \(developText(name))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Subtract " + name {
                    return String(
                        localized: "Subtract \(developText(name))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Intersect " + name {
                    return String(
                        localized: "Intersect \(developText(name))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
            }
            for mask in recipe.masks {
                if title == "Duplicate " + mask.name {
                    return String(
                        localized: "Duplicate \(mask.name)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Hide " + mask.name {
                    return String(
                        localized: "Hide \(mask.name)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Show " + mask.name {
                    return String(
                        localized: "Show \(mask.name)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Invert " + mask.name {
                    return String(
                        localized: "Invert \(mask.name)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
                if title == "Reset " + mask.name {
                    return String(
                        localized: "Reset \(mask.name)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )
                }
            }
        }
        if case .retouch = action {
            if title == "New Source" {
                return String(
                    localized: "New Source",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            if title == "Add to Object" {
                return String(
                    localized: "Add to Object",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            for mode in RetouchSpot.Mode.allCases where title == mode.name {
                return developText(mode.name)
            }
            for parameter in ParameterID.spotParameters where title == "Spot " + parameter.spec.label {
                return String(
                    localized: "Spot \(developText(parameter.spec.label))",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            for label in FoundThingText.canonicalLabels where title == "Remove " + label.capitalized {
                return String(
                    localized: "Remove \(FoundThingText.display(label).capitalized)",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            for pick in SpotPick.allCases where title == "Remove " + pick.name {
                return String(
                    localized: "Remove \(developText(pick.name))",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
            for mode in RetouchSpot.Mode.allCases where title == mode.name + " Brush" {
                return String(
                    localized: "\(developText(mode.name)) Brush",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
        return nil
    }

    var localizedName: String {
        switch (localizedBefore, localizedAfter) {
        case let (before?, after?): "\(localizedTitle): \(before) → \(after)"
        case let (nil, after?): "\(localizedTitle): \(after)"
        default: localizedTitle
        }
    }

    var localizedBefore: String? {
        before.map(localizedValue)
    }

    var localizedAfter: String? {
        if case .baseLook = action, after == recipe.baseLook.name {
            return recipe.baseLook.localizedName
        }
        return after.map(localizedValue)
    }

    private static func localizedOrientation(_ orientation: BorderOrientation) -> String {
        if orientation == .landscape {
            return String(
                localized: "border.orientation.landscape",
                defaultValue: "Landscape",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        return developText(orientation.name)
    }

    private func localizedValue(_ value: String) -> String {
        let choices: [String]
        switch action {
        case .treatment: return Treatment.allCases.first { $0.name == value }?.localizedName ?? value
        case .whiteBalance: choices = WhiteBalanceMode.allCases.map(\.name)
        case .upright: choices = UprightMode.allCases.map(\.name) + ["Off"]
        case .adjustment(.borderOrientation):
            return BorderOrientation.allCases.first(where: { $0.name == value }).map(Self.localizedOrientation) ?? value
        default: return value
        }
        return choices.contains(value) ? developText(value) : value
    }
}
