import Foundation

/// Scene-object labels only; detector tags and prompts retain their original values.
enum FoundThingText {
    static let canonicalLabels: Set<String> = [
        "trash",
        "litter",
        "plastic bag",
        "bottle",
        "can",
        "cigarette butt",
        "power line",
        "cable",
        "sign",
        "traffic cone",
        "car",
        "person",
        "bird",
    ]

    static func display(_ canonical: String) -> String {
        switch canonical {
        case "trash": String(
                localized: "findThing.trash",
                defaultValue: "trash",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "litter": String(
                localized: "findThing.litter",
                defaultValue: "litter",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "plastic bag": String(
                localized: "findThing.plasticBag",
                defaultValue: "plastic bag",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "bottle": String(
                localized: "findThing.bottle",
                defaultValue: "bottle",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "can": String(
                localized: "findThing.can",
                defaultValue: "can",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "cigarette butt": String(
                localized: "findThing.cigaretteButt",
                defaultValue: "cigarette butt",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "power line": String(
                localized: "findThing.powerLine",
                defaultValue: "power line",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "cable": String(
                localized: "findThing.cable",
                defaultValue: "cable",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "sign": String(
                localized: "findThing.sign",
                defaultValue: "sign",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "traffic cone": String(
                localized: "findThing.trafficCone",
                defaultValue: "traffic cone",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "car": String(
                localized: "findThing.car",
                defaultValue: "car",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "person": String(
                localized: "findThing.person",
                defaultValue: "person",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case "bird": String(
                localized: "findThing.bird",
                defaultValue: "bird",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        default: canonical
        }
    }
}
