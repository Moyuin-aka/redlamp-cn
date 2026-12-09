import RedlampEngineAPI
import Testing
@testable import RedlampUI

struct AdjustmentSearchLocalizationTests {
    @Test func `localized slider search retains the exact original English context terms`() {
        let result = AdjustmentSearch.Result(parameter: ColorBand.orange.hueParameter, panel: .colorMixer)
        #expect(result.englishContext == "Color Mixer, Orange")
        #expect(Array(AdjustmentSearch.searchTerms(result).prefix(3)) == [
            "Orange",
            "Orange Hue",
            "Color Mixer, Orange",
        ])
        #expect(SearchMatcher.score(
            SearchMatcher.words("color mixer orange"), terms: AdjustmentSearch.searchTerms(result),
        ) != nil)
    }

    @Test func `grouped sliders retain their original English panel and group alias`() {
        let result = AdjustmentSearch.Result(parameter: .sharpenAmount, panel: .detail)
        #expect(result.englishContext == "Detail, Sharpening")
        #expect(AdjustmentSearch.searchTerms(result).contains("Detail, Sharpening"))
    }

    @Test func `grouped Chinese parameter names compose without English spaces`() {
        let chinese = ParameterID.groupedDisplayName("橙色", "色相", format: "%@%@")
        #expect(chinese == "橙色色相")
        #expect(ParameterID.groupedDisplayName("阴影", "色相", format: "%@%@") == "阴影色相")
        #expect(ParameterID.groupedDisplayName("Orange", "Hue", format: "%@ %@") == "Orange Hue")
        #expect(ColorBand.orange.hueParameter.displayName == "Orange Hue")
        #expect(SearchMatcher.score(SearchMatcher.words("橙色色相"), terms: [chinese]) != nil)
    }
}
