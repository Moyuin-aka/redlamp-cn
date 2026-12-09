import RedlampEngineAPI
import Testing

struct CameraProfilePresentationTests {
    @Test func `display metadata leaves canonical profile identity and summary unchanged`() {
        let reference = BaseLookReference(id: "local/adobe/example", version: 1, name: "My Profile")
        let plain = CameraProfileLook(
            reference: reference,
            group: .own("My Group"),
            summary: "Original summary",
            leftOut: ["Clarity +8"],
        )
        var presented = plain
        presented.presentation = .cameraProfile(
            isAdobe: false,
            cameraModel: "My, read from Camera",
            folder: "/Users/owner/Profiles",
            embedPolicy: 2,
        )
        #expect(plain == presented)
        #expect(plain.hashValue == presented.hashValue)
        #expect(Set([plain, presented]).count == 1)
        #expect(presented.reference == reference)
        #expect(presented.summary == "Original summary")
        #expect(presented.group == .own("My Group"))
        #expect(presented.leftOut == ["Clarity +8"])
    }
}
