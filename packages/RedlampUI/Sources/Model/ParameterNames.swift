import Foundation
import RedlampEngineAPI

public extension ParameterID {
    /// The slider's name where its panel isn't in view: "Exposure", "Orange Saturation",
    /// "Shadows Hue", "Grain Size". History steps and the command palette use it.
    var displayName: String {
        let label = spec.label
        if let band = ColorBand.allCases.first(where: { $0.hueParameter == self }) {
            return "\(band.name) Hue"
        }
        if let band = ColorBand.allCases.first(where: { $0.saturationParameter == self }) {
            return "\(band.name) Saturation"
        }
        if let band = ColorBand.allCases.first(where: { $0.luminanceParameter == self }) {
            return "\(band.name) Luminance"
        }
        if let range = GradingRange.allCases.first(where: {
            [$0.hueParameter, $0.saturationParameter, $0.luminanceParameter].contains(self)
        }) {
            return "\(range.name) \(label)"
        }
        if let name = Self.names[self] {
            return name
        }
        if let group = AdjustmentSearch.groups[self] {
            return "\(group) \(label)"
        }
        if PanelID.toneCurve.parameters.contains(self) {
            return "Curve \(label)"
        }
        return label
    }

    /// Presentation label only. `displayName` remains the canonical history title.
    var localizedDisplayName: String {
        let label = developText(spec.label)
        if let band = ColorBand.allCases.first(where: { $0.hueParameter == self }) {
            return Self.groupedDisplayName(developText(band.name), developText("Hue"))
        }
        if let band = ColorBand.allCases.first(where: { $0.saturationParameter == self }) {
            return Self.groupedDisplayName(developText(band.name), developText("Saturation"))
        }
        if let band = ColorBand.allCases.first(where: { $0.luminanceParameter == self }) {
            return Self.groupedDisplayName(developText(band.name), developText("Luminance"))
        }
        if let range = GradingRange.allCases.first(where: {
            [$0.hueParameter, $0.saturationParameter, $0.luminanceParameter].contains(self)
        }) {
            return Self.groupedDisplayName(developText(range.name), label)
        }
        if let name = Self.names[self] {
            return developText(name)
        }
        if let group = AdjustmentSearch.groups[self] {
            return Self.groupedDisplayName(developText(group), label)
        }
        if PanelID.toneCurve.parameters.contains(self) {
            return Self.groupedDisplayName(developText("Curve"), label)
        }
        return label
    }

    internal static func groupedDisplayName(_ group: String, _ label: String, format: String? = nil) -> String {
        let pattern = format ?? String(
            localized: "parameter.groupedName",
            defaultValue: "%@ %@",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        )
        return String(format: pattern, group, label)
    }

    /// Lightroom's own names where "group label" would read oddly.
    private static let names: [ParameterID: String] = [
        .noiseLuminance: "Luminance Noise Reduction",
        .noiseLuminanceDetail: "Luminance Detail",
        .noiseLuminanceContrast: "Luminance Contrast",
        .noiseColor: "Color Noise Reduction",
        .noiseColorDetail: "Color Detail",
        .noiseColorSmoothness: "Color Smoothness",
        .vignetteAmount: "Vignette Amount",
        .vignetteMidpoint: "Vignette Midpoint",
        .vignetteRoundness: "Vignette Roundness",
        .vignetteFeather: "Vignette Feather",
        .vignetteHighlights: "Vignette Highlights",
    ]
}
