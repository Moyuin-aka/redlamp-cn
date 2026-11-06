import Testing
@testable import RedlampUI

struct SearchMatcherTests {
    @Test func `two Han characters can match inside a translated label`() {
        #expect(SearchMatcher.score(["曝光"], terms: ["调整曝光"]) == 1)
        #expect(SearchMatcher.score(["平衡"], terms: ["白平衡"]) == 1)
        #expect(SearchMatcher.score(["曝光"], terms: ["曝光"]) == 3)
        #expect(SearchMatcher.score(["曝光"], terms: ["曝光补偿"]) == 2)
        #expect(SearchMatcher.score(["光"], terms: ["调整曝光"]) == nil)
    }

    @Test func `short Latin and mixed queries retain established matching rules`() {
        #expect(SearchMatcher.score(["on"], terms: ["tone"]) == nil)
        #expect(SearchMatcher.score(["ton"], terms: ["split tone"]) == 2)
        #expect(SearchMatcher.score(["one"], terms: ["split tone"]) == 1)
        #expect(SearchMatcher.score(["度a"], terms: ["温度abc"]) == nil)
        #expect(SearchMatcher.score(SearchMatcher.words("colour"), terms: ["Color"]) == 3)
        #expect(SearchMatcher.score(["曝光", "balance"], terms: ["调整曝光", "White Balance"]) == 4)
    }
}
