import Foundation
import RedlampEngineAPI
import RedlampRecipes

extension RecipeIssue {
    var localizedMessage: String {
        guard let presentation else {
            return message == "the file is larger than 16 MB" ? auxiliaryText(message) : message
        }
        guard Self.presentationCodes.contains(presentation.code),
              presentation.template.components(separatedBy: "%@").count - 1 == presentation.arguments.count
        else { return message }
        let canonical = presentation.arguments.isEmpty ? presentation.template
            : String(format: presentation.template, arguments: presentation.arguments.map { $0 as CVarArg })
        guard canonical == message else { return message }
        var arguments = presentation.arguments
        if [
            "recipe.issue.value-not-number",
            "recipe.issue.unsupported-value",
            "recipe.issue.excluded-value",
            "recipe.issue.clamped-value",
        ].contains(presentation.code),
            let first = arguments.first, let parameter = ParameterID(rawValue: first) {
            arguments[0] = "\(parameter.localizedDisplayName) (\(first))"
        } else if presentation.code == "recipe.issue.invalid-channel-curve", let first = arguments.first {
            arguments[0] = developText(first.capitalized)
        }
        let format = RedlampLocalization.bundle.localizedString(
            forKey: presentation.code, value: presentation.template, table: "Auxiliary",
        )
        return arguments.isEmpty ? format : String(format: format, arguments: arguments.map { $0 as CVarArg })
    }

    private static let presentationCodes: Set<String> = [
        "recipe.issue.clamped-value",
        "recipe.issue.excluded-value",
        "recipe.issue.file-too-large",
        "recipe.issue.invalid-channel-curve",
        "recipe.issue.invalid-look-id",
        "recipe.issue.invalid-point-curve",
        "recipe.issue.invalid-recipe-id",
        "recipe.issue.invalid-version",
        "recipe.issue.look-amount-not-number",
        "recipe.issue.look-error",
        "recipe.issue.look-parameters-out-of-range",
        "recipe.issue.missing-look",
        "recipe.issue.missing-name",
        "recipe.issue.newer-format",
        "recipe.issue.newer-rendering",
        "recipe.issue.not-a-recipe",
        "recipe.issue.reserved-look-namespace",
        "recipe.issue.reserved-recipe-namespace",
        "recipe.issue.shortened-name",
        "recipe.issue.too-many-looks",
        "recipe.issue.trimmed-tags",
        "recipe.issue.unknown-fields",
        "recipe.issue.unknown-includes",
        "recipe.issue.unknown-values",
        "recipe.issue.unsupported-look-space",
        "recipe.issue.unsupported-value",
        "recipe.issue.value-not-number",
    ]
}

extension RecipeImportSummary {
    var localizedFailures: [String] {
        items.compactMap { item in
            guard case let .failed(canonical) = item.outcome else { return nil }
            let reason: String = if let error = item.error, Self.canonicalReason(error) == canonical {
                Self.localizedReason(error)
            } else {
                canonical == "There are no Lightroom presets or Fujifilm LUTs in this folder" ?
                    auxiliaryText(canonical) : canonical
            }
            return "\(item.file.lastPathComponent): \(reason)"
        }
    }

    private static func localizedTableReason(_ reason: String) -> String {
        let known: Set = [
            "DOMAIN_MAX must exceed DOMAIN_MIN",
            "no LUT_3D_SIZE or LUT_1D_SIZE line",
            "a row isn't three numbers",
            "a Mesh line gives the mesh size and output bits, as in Mesh 4 12",
            "a row isn't three whole numbers",
            "no line of input mesh points",
            "the input mesh points must increase",
            "values can't be negative",
            "values above 65535 aren't 10, 12 or 16-bit",
        ]
        if known.contains(reason) {
            return auxiliaryText(reason)
        }
        func captures(_ pattern: String) -> [String]? {
            guard let regex = try? NSRegularExpression(pattern: pattern),
                  let match = regex.firstMatch(in: reason, range: NSRange(reason.startIndex..., in: reason))
            else { return nil }
            return (1 ..< match.numberOfRanges).compactMap { place in
                Range(match.range(at: place), in: reason).map { String(reason[$0]) }
            }
        }
        if let values = captures("^expected ([0-9]+) rows, found ([0-9]+)$") {
            return String(
                localized: "expected \(values[0]) rows, found \(values[1])",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if let values = captures("^expected ([0-9]+) rows for the 1D table$") {
            return String(
                localized: "expected \(values[0]) rows for the 1D table",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if let values = captures("^the Mesh line gives ([0-9]+) points, but the mesh has ([0-9]+)$") {
            return String(
                localized: "the Mesh line gives \(values[0]) points, but the mesh has \(values[1])",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        if let values = captures("^a value exceeds the Mesh line's ([0-9]+) bits$") {
            return String(
                localized: "a value exceeds the Mesh line's \(values[0]) bits",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        return reason
    }

    private static func canonicalReason(_ error: any Error) -> String {
        let text = error is CocoaError ? error.localizedDescription : "\(error)"
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    private static func localizedReason(_ error: any Error) -> String {
        let text: String = switch error {
        case let error as RecipeValidationError:
            error.issues.filter { $0.severity == .error }.map(\.localizedMessage).joined(separator: "; ")
        case let error as LightroomPresetError:
            switch error {
            case .notAPreset: String(
                    localized: "This isn't a Lightroom develop preset",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .unsupportedProcessVersion(version):
                String(
                    localized: "Lightroom process version \(version) predates Process 2012, whose sliders Redlamp maps",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        case let error as LookTableImportError:
            switch error {
            case let .notACube(reason): String(
                    localized: "not a .cube file: \(Self.localizedTableReason(reason))",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .notA3DL(reason): String(
                    localized: "not a .3dl file: \(Self.localizedTableReason(reason))",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .unsupportedSize(size): String(
                    localized: "tables of \(String(size)) points aren't supported (2 to 65)",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .notAHaldImage(width, height):
                String(
                    localized: "a \(String(width))×\(String(height)) image isn't a HaldCLUT (it must be level³ square)",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case .unreadableImage: String(
                    localized: "the image can't be read",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        case let error as LookTable.TableError:
            switch error {
            case let .unsupportedSize(size): String(
                    localized: "look tables must be 2 to 65 points per side, not \(String(size))",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .wrongValueCount(expected, actual): String(
                    localized: "expected \(String(expected)) values, found \(String(actual))",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            case let .invalidValue(index): String(
                    localized: "value \(String(index)) is not a finite number in -0.5...1.5",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
            }
        case is CocoaError: error.localizedDescription
        default: "\(error)"
        }
        return text.prefix(1).uppercased() + text.dropFirst()
    }
}
