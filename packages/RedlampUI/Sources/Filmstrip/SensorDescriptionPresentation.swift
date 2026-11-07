import Foundation

/// Only the exact descriptor grammar emitted by FocusStackCache is interpreted here.
enum SensorDescriptionPresentation {
    struct FocusStack: Equatable {
        let frames: Int
        let sensor: String
        let failedFrames: Int?
    }

    static func focusStack(_ description: String) -> FocusStack? {
        let pattern = #"^Focus stack of ([1-9][0-9]*), ([^,\r\n]+?)(?:, ([1-9][0-9]*) (frame|frames) couldn't be read)?$"#
        guard let expression = try? NSRegularExpression(pattern: pattern),
              let match = expression.firstMatch(
                  in: description,
                  range: NSRange(description.startIndex..., in: description),
              ),
              match.range.length == description.utf16.count,
              let countRange = Range(match.range(at: 1), in: description),
              let frames = Int(description[countRange]),
              let sensorRange = Range(match.range(at: 2), in: description)
        else { return nil }
        let sensor = String(description[sensorRange])
        guard sensor == sensor.trimmingCharacters(in: .whitespaces), !sensor.isEmpty else { return nil }
        var failedFrames: Int?
        if let failedRange = Range(match.range(at: 3), in: description) {
            guard let failed = Int(description[failedRange]),
                  let nounRange = Range(match.range(at: 4), in: description),
                  description[nounRange] == (failed == 1 ? "frame" : "frames")
            else { return nil }
            failedFrames = failed
        }
        return FocusStack(frames: frames, sensor: sensor, failedFrames: failedFrames)
    }
}
