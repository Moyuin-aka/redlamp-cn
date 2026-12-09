import RedlampEngineAPI
import Testing
@testable import RedlampUI

struct CameraProfileLocalizationTests {
    @Test func `profile help preserves delimiter-like user names and paths without parsing them`() {
        let camera = "My, read from Camera"
        let folder = "/Users/owner/Profiles, read from Elsewhere"
        let summary = "A camera profile for the \(camera), read from \(folder). Its embed policy is never to be embedded; Redlamp never copies or embeds it."
        let descriptor = CameraProfileLook(
            reference: BaseLookReference(id: "local/adobe/example", version: 1, name: "My Profile"),
            group: .own("My Group"), summary: summary,
            presentation: .cameraProfile(isAdobe: false, cameraModel: camera, folder: folder, embedPolicy: 2),
        )
        #expect(descriptor.localizedSummary.contains(camera))
        #expect(descriptor.localizedSummary.contains(folder))
        #expect(descriptor.summary == summary)
        #expect(descriptor.reference.name == "My Profile")
    }

    @Test func `an unknown or modified profile summary remains verbatim`() {
        let descriptor = CameraProfileLook(
            reference: BaseLookReference(id: "local/adobe/example", version: 1, name: "My Profile"),
            group: .own(nil), summary: "User-authored description",
            presentation: .cameraProfile(isAdobe: false, cameraModel: "Camera", folder: "/Profiles", embedPolicy: nil),
        )
        #expect(descriptor.localizedSummary == "User-authored description")
    }
}
