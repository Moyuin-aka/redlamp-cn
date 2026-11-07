import Foundation
import RedlampEngineAPI

extension ModelInfo {
    var localizedPurpose: String {
        guard Self.builtInPurposes[id] == purpose else { return purpose }
        return auxiliaryText(purpose)
    }

    var localizedMemoryNote: String? {
        guard !fitsThisMac, let minimumMemory else { return nil }
        return String(
            localized: "Needs \(Self.displayMemory(minimumMemory)) of memory; this Mac has \(Self.displayMemory(Int(ProcessInfo.processInfo.physicalMemory))).",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
    }

    var localizedUntestedNote: String? {
        guard !testedOnThisMac, let testedMemory else { return nil }
        return String(
            localized: "Not tested on Macs with less than \(Self.displayMemory(testedMemory)) of memory; it may be slow or not work on this one (\(Self.displayMemory(Int(ProcessInfo.processInfo.physicalMemory)))).",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
    }

    func localizedUntestedCaution(for feature: String) -> String? {
        guard !testedOnThisMac, let testedMemory else { return nil }
        return String(
            localized: "\(feature) hasn't been tested on Macs with less than \(Self.displayMemory(testedMemory)) of memory, and may be slow or not work on this one (\(Self.displayMemory(Int(ProcessInfo.processInfo.physicalMemory)))).",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
    }

    private static func displayMemory(_ bytes: Int) -> String {
        ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .memory)
    }

    private static let builtInPurposes: [String: String] = [
        "vitmatte-base": "Stray hairs on the edges of Subject, Background and People masks.",
        "owlv2-base": "Finding things named in words to remove: litter, signs, cables, cars, people, birds.",
        "depth-anything-v2-small": "Depth Range masks for photos without an embedded depth map.",
        "sam3": "Landscape masks (water, vegetation, mountains, architecture, natural and artificial ground) and the People parts Vision can't give: hair, facial hair, body skin and clothes.",
        "depth-anything-3-mono-large": "Sky masks (with Segment Anything) and Depth Range masks, from one model.",
        "flux2-klein-4b-fill": "Generative Remove: fills areas too large for content-aware Remove, labelled as generated fill.",
        "sam2.1-baseplus": "Evaluation: Objects and Sky with Segment Anything 2.1 base+, for the mask bench (MSK-40), set by REDLAMP_SAM_MODEL=sam2.1-baseplus.",
        "sam2.1-large": "Evaluation: Objects and Sky with the largest Segment Anything 2.1, for the mask bench (MSK-40), set by REDLAMP_SAM_MODEL=sam2.1-large.",
        "sam2.1-tiny": "Objects masks: click an object to select it, click again to add or remove parts. Sky masks too, with Depth Anything 3.",
    ]
}
