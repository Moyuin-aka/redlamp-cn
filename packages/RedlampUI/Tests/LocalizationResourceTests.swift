import Foundation
import RedlampDesign
import Testing
@testable import RedlampUI

struct LocalizationResourceTests {
    @Test func `framework resources contain both supported languages`() throws {
        for bundle in [RedlampLocalization.bundle, DesignLocalization.bundle] {
            for language in ["en", "zh-Hans"] {
                let path = try #require(bundle.path(forResource: language, ofType: "lproj"))
                #expect(Bundle(path: path) != nil)
            }
        }
    }

    @Test func `Chinese and English labels resolve from their owning frameworks`() throws {
        let cases: [(Bundle, String, String, String)] = [
            (RedlampLocalization.bundle, "Develop", "Exposure", "曝光"),
            (RedlampLocalization.bundle, "Develop", "White Balance", "白平衡"),
            (RedlampLocalization.bundle, "Shell", "Library", "图库"),
            (DesignLocalization.bundle, "Design", "Exposure", "曝光"),
        ]
        for (owner, table, key, chinese) in cases {
            let zh = try localizedBundle(owner, language: "zh-Hans")
            let en = try localizedBundle(owner, language: "en")
            #expect(zh.localizedString(forKey: key, value: nil, table: table) == chinese)
            #expect(en.localizedString(forKey: key, value: nil, table: table) == key)
        }
    }

    @Test func `interpolated percentage resources preserve a literal percent sign`() throws {
        let zh = try localizedBundle(RedlampLocalization.bundle, language: "zh-Hans")
        let template = zh.localizedString(forKey: "Downloading model… %@%%", value: nil, table: "Develop")
        #expect(template != "Downloading model… %@%%")
        let result = String(format: template, "42")
        #expect(result.contains("42%"))
        #expect(!result.contains("%%"))
    }

    private func localizedBundle(_ owner: Bundle, language: String) throws -> Bundle {
        let path = try #require(owner.path(forResource: language, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }
}
