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

    @Test func `orientation and treatment words have distinct photographic meanings`() throws {
        let zh = try localizedBundle(RedlampLocalization.bundle, language: "zh-Hans")
        let en = try localizedBundle(RedlampLocalization.bundle, language: "en")
        #expect(zh.localizedString(forKey: "Landscape", value: nil, table: "Develop") == "风景")
        #expect(zh.localizedString(forKey: "border.orientation.landscape", value: nil, table: "Develop") == "横向")
        #expect(en.localizedString(forKey: "border.orientation.landscape", value: nil, table: "Develop") == "Landscape")
        #expect(zh.localizedString(forKey: "treatment.color", value: nil, table: "Develop") == "彩色")
        #expect(en.localizedString(forKey: "treatment.color", value: nil, table: "Develop") == "Color")
        #expect(zh.localizedString(forKey: "Tint", value: nil, table: "Settings") == "着色强度")
        let design = try localizedBundle(DesignLocalization.bundle, language: "zh-Hans")
        #expect(design.localizedString(forKey: "Tint", value: nil, table: "Design") == "色调")
    }

    private func localizedBundle(_ owner: Bundle, language: String) throws -> Bundle {
        let path = try #require(owner.path(forResource: language, ofType: "lproj"))
        return try #require(Bundle(path: path))
    }
}
