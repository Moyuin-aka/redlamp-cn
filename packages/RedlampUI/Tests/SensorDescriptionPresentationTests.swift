import Testing
@testable import RedlampUI

struct SensorDescriptionPresentationTests {
    @Test func `the known focus stack grammar retains the sensor and failure count`() {
        #expect(SensorDescriptionPresentation
            .focusStack("Focus stack of 12, RGGB Bayer") == SensorDescriptionPresentation.FocusStack(
                frames: 12,
                sensor: "RGGB Bayer",
                failedFrames: nil,
            ))
        #expect(SensorDescriptionPresentation
            .focusStack("Focus stack of 1, Linear DNG, 1 frame couldn't be read") == SensorDescriptionPresentation
            .FocusStack(
                frames: 1,
                sensor: "Linear DNG",
                failedFrames: 1,
            ))
        #expect(SensorDescriptionPresentation
            .focusStack("Focus stack of 12, X-Trans, 3 frames couldn't be read") == SensorDescriptionPresentation
            .FocusStack(
                frames: 12,
                sensor: "X-Trans",
                failedFrames: 3,
            ))
    }

    @Test func `unknown and malformed descriptors are left uninterpreted`() {
        let descriptions = [
            "RGGB Bayer", "My Camera Sensor", "Focus stack", "Focus stack of zero, Bayer",
            "Focus stack of 0, Bayer", "Focus stack of 01, Bayer", "Focus stack of 3, ",
            "Focus stack of 3, Bayer, 1 frames couldn't be read", "Focus stack of 3, Bayer, one frame couldn't be read",
            "Focus stack of 3, Bayer, 2 frame couldn't be read", "Focus stack of 3, Bayer\nextra",
        ]
        for description in descriptions {
            #expect(SensorDescriptionPresentation.focusStack(description) == nil)
        }
    }
}
