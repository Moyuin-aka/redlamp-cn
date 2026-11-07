import Foundation
import RedlampEngineAPI
import Testing
@testable import RedlampRecipes

struct CameraBenchPresentationMetadataTests {
    @Test func `display annotations preserve canonical check JSON and identity`() throws {
        let plain = BenchCheck(
            id: "decode.black",
            version: 3,
            verdict: .warn,
            measurements: ["black": 128],
            summary: "The black level (128.0) agrees with the sensor.",
            tracker: "CAM-12",
        )
        let shown = CameraBenchDisplayMetadata.attach(plain)
        #expect(shown.presentation != nil)
        #expect(shown.presentation?.canonicalText == plain.summary)
        #expect(shown == plain)
        #expect(shown.hashValue == plain.hashValue)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        #expect(try encoder.encode(shown) == encoder.encode(plain))
        let decoded = try JSONDecoder().decode(BenchCheck.self, from: encoder.encode(shown))
        #expect(decoded == plain)
        #expect(decoded.presentation == nil)
    }

    @Test func `all display rules compile and unknown diagnostic text stays unannotated`() {
        #expect(CameraBenchDisplayMetadata.rules.count == CameraBenchDisplayMetadata.definitions.count)
        let unknown = BenchCheck(
            id: "future.check",
            version: 1,
            verdict: .skipped,
            summary: "Unknown provider diagnostic",
        )
        #expect(CameraBenchDisplayMetadata.attach(unknown).presentation == nil)
    }
}
