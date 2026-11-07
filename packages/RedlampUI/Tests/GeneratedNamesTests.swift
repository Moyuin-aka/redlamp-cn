import Testing
@testable import RedlampUI

struct GeneratedNamesTests {
    @Test func `new versions count English and translated names without renaming them`() {
        let names = ["Copy 2", "副本 7", "My renamed version", "Copycat 99"]
        #expect(GeneratedNames.nextNumber(
            among: names, englishPrefix: "Copy ", translatedPrefix: "副本 ",
        ) == 8)
        #expect(names == ["Copy 2", "副本 7", "My renamed version", "Copycat 99"])
    }

    @Test func `English version numbering keeps its previous maximum rule`() {
        #expect(GeneratedNames.nextNumber(
            among: ["Copy 2", "Copy 9", "Copy1", "Renamed"], englishPrefix: "Copy ", translatedPrefix: "Copy ",
        ) == 10)
    }

    @Test func `new masks count both prefixes and preserve English unprefixed number behavior`() {
        #expect(GeneratedNames.nextNumber(
            among: ["Mask 2", "蒙版 4", "蒙版7", "User subject"], englishPrefix: "Mask ", translatedPrefix: "蒙版",
            replacingOccurrences: true,
        ) == 8)
        #expect(GeneratedNames.nextNumber(
            among: ["7", "Mask 2"], englishPrefix: "Mask ", translatedPrefix: "Mask ", replacingOccurrences: true,
        ) == 8)
    }
}
