import Foundation
import RedlampEngineAPI
import RedlampRecipes

extension LightroomImportReport.Entry {
    var localizedLine: String {
        guard let note = note?.trimmingCharacters(in: .whitespacesAndNewlines), !note.isEmpty else { return setting }
        return "\(setting): \(LightroomNoteText.localized(note) ?? note)"
    }
}

/// Matches only converter-owned complete sentences, keeping profile names, values and raw setting keys verbatim.
private enum LightroomNoteText {
    private static let known: Set<String> = [
        "Custom white balance from IncrementalTemperature and IncrementalTint, carried as Red and Blue Shift.",
        "Custom white balance, but the preset has no temperature or tint to set.",
        "Its value can't be read.",
        "Lightroom applies the B&W mix only to black-and-white photos, and this preset doesn't make one.",
        "Lightroom doesn't apply HSL Luminance to a black-and-white photo; Redlamp's Luminance sliders hold the B&W mix instead.",
        "Lightroom works Auto out for each photo, and a recipe holds fixed values.",
        "Lightroom's relative white balance for JPEGs and other rendered photos, carried as Red and Blue Shift, one unit for one (±100 is ±0.3 EV on red or blue, not yet measured against Lightroom). Redlamp applies the shift to raw photos too.",
        "Not in this Split Toning preset: Lightroom renders Split Toning with Blending at 100.",
        "Process 2010's Blacks, which Process 2012 replaced with Blacks2012.",
        "Process 2010's Clarity, which Process 2012 replaced with Clarity2012.",
        "Process 2010's Contrast, which Process 2012 replaced with Contrast2012.",
        "Process 2010's Exposure, which Process 2012 replaced with Exposure2012.",
        "Process 2010's Fill Light, which Process 2012 replaced with Shadows2012.",
        "Process 2010's Recovery, which Process 2012 replaced with Highlights2012.",
        "Process 2010's point curve, which Process 2012 replaced with ToneCurvePV2012.",
        "Red-eye corrections belong to each photo, so recipes don't carry them.",
        "Redlamp doesn't convert Lightroom's profiles, so the photo keeps its Base Look.",
        "Redlamp doesn't edit in HDR yet.",
        "Redlamp doesn't read this setting.",
        "Redlamp has no Lens Blur yet.",
        "Redlamp has no Point Color yet.",
        "Redlamp has no separate B&W mix: its Color Mixer's Luminance brightens or darkens each colour before the photo turns grey.",
        "Redlamp has one white balance for raw and rendered photos, so the preset's Temperature and Tint are used.",
        "Redlamp keeps Heal and Clone spots with each photo, so recipes don't carry them.",
        "Redlamp keeps Transform with each photo, so recipes don't carry it.",
        "Redlamp keeps calibration with each photo, so recipes don't carry it.",
        "Redlamp keeps lens corrections with each photo, so recipes don't carry them.",
        "Redlamp keeps lens corrections with each photo, so recipes don't carry them. Redlamp applies a photo's own lens profile unless it's switched off.",
        "Redlamp keeps lens corrections with each photo, so recipes don't carry them. This preset switches the lens profile off; Redlamp applies it by default.",
        "Redlamp keeps masks with each photo, so recipes don't carry them.",
        "Redlamp keeps the crop with each photo, so recipes don't carry it.",
        "Redlamp's point curve holds up to 64 points.",
        "Redlamp's recipes apply to photos from every camera.",
        "Rendered as Highlight Priority, the only style Redlamp's vignette has.",
        "The size Camera Raw crops to; Redlamp sets the size when exporting.",
        "Upright is worked out for each photo, and Redlamp keeps Transform with each photo, so recipes don't carry it.",
    ]

    static func localized(_ note: String) -> String? {
        if known.contains(note) {
            return auxiliaryText(note)
        }
        for mode in WhiteBalanceMode.allCases where note == "The white balance, \(mode.name), sets it." {
            return String(
                localized: "The white balance, \(developText(mode.name)), sets it.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        let balancePrefix = "Lightroom's white balance “"
        let balanceSuffix = "” isn't one Redlamp has."
        if note.hasPrefix(balancePrefix), note.hasSuffix(balanceSuffix) {
            let name = String(note.dropFirst(balancePrefix.count).dropLast(balanceSuffix.count))
            return String(
                localized: "Lightroom's white balance “\(name)” isn't one Redlamp has.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        let clampPrefix = "Clamped to "
        let clampSuffix = ", the end of Redlamp's range."
        if note.hasPrefix(clampPrefix), note.hasSuffix(clampSuffix) {
            let value = String(note.dropFirst(clampPrefix.count).dropLast(clampSuffix.count))
            return String(
                localized: "Clamped to \(value), the end of Redlamp's range.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        let profilePrefix = "The profile “"
        let profileSuffix = "” isn't carried over: Redlamp doesn't convert Lightroom's profiles, so the photo keeps its Base Look."
        if note.hasPrefix(profilePrefix), note.hasSuffix(profileSuffix) {
            let name = String(note.dropFirst(profilePrefix.count).dropLast(profileSuffix.count))
            return String(
                localized: "The profile “\(name)” isn't carried over: \(auxiliaryText("Redlamp doesn't convert Lightroom's profiles, so the photo keeps its Base Look."))",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
        for first in known.sorted(by: { $0.count > $1.count }) where note.hasPrefix(first + " ") {
            if let rest = localized(String(note.dropFirst(first.count + 1))) {
                return auxiliaryText(first) + " " + rest
            }
        }
        return nil
    }
}
