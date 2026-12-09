import Foundation
import RedlampLibrary

/// UI resources belong to the framework, including when it is hosted by the harness or tests.
public enum RedlampLocalization {
    public static let bundle = Bundle(for: BundleToken.self)

    private final class BundleToken: NSObject {}
}

public extension RedlampLocalization {
    /// Only canonical built-in enum labels enter this lookup; user-authored names bypass it.
    static func shellTitle(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "Shell")
    }
}

public extension RedlampLocalization {
    /// Export policies and built-in presets keep their canonical encoded names.
    static func exportTitle(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "Export")
    }
}

public extension RedlampLocalization {
    /// Screen summaries use canonical built-in unit names, never filenames or user text.
    static func libraryCount(_ value: Int, _ noun: String, plural: String? = nil) -> String {
        let canonical = value == 1 ? noun : (plural ?? noun + "s")
        let unit = bundle.localizedString(forKey: canonical, value: canonical, table: "LibraryUI")
        return String(localized: "\(value.formatted()) \(unit)", table: "LibraryUI", bundle: bundle)
    }
}

public extension RedlampLocalization {
    /// Callers supply a known built-in label, keeping custom labels and stored names separate.
    static func libraryTitle(_ canonical: String) -> String {
        bundle.localizedString(forKey: canonical, value: canonical, table: "LibraryUI")
    }
}

public extension NamingTemplateError {
    var localizedMessage: String {
        guard let presentation else { return message }
        let template = RedlampLocalization.bundle.localizedString(
            forKey: presentation.key, value: presentation.key, table: "LibraryUI",
        )
        var arguments = presentation.arguments
        if ["%@ is missing before this %@", "%@ is a word, such as %@"].contains(presentation.key),
           let first = arguments.first,
           ["a token's name", "a modifier's name"].contains(first) {
            arguments[0] = RedlampLocalization.libraryTitle(first)
        }
        let text = arguments.isEmpty ? template : String(
            format: template, locale: Locale.current, arguments: arguments.map { $0 as CVarArg },
        )
        guard let suggestion = presentation.suggestion else { return text }
        return text + String(
            localized: "; did you mean \(suggestion)?", table: "LibraryUI", bundle: RedlampLocalization.bundle,
        )
    }
}

public extension FileConflict {
    var localizedDescription: String {
        switch reason {
        case .taken:
            String(localized: "\(path) is already there", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .gone:
            String(localized: "\(path) isn't there any more", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .changed:
            String(
                localized: "\(path) has changed since the batch was planned",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .noFolder:
            String(localized: "\(path) has no folder to go in", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        }
    }
}

public extension FileOperationError {
    var localizedMessage: String {
        switch self {
        case let .conflicts(conflicts):
            let shown = conflicts.prefix(3).map(\.localizedDescription).joined(separator: "; ")
            let more = conflicts.count > 3
                ? String(
                    localized: ", and \(conflicts.count - 3) more",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ) : ""
            return String(
                localized: "Nothing was moved: \(shown)\(more)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .unfinished:
            return String(
                localized: "A rename, move or copy a forced quit cut short is still being finished",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .noSuchBatch, .damagedJournal:
            return String(
                localized: "The journal no longer has it, so it can't be undone",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .newerJournal:
            return String(
                localized: "A newer Redlamp wrote it in the journal, so this one can't undo it",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .nothingToUndo:
            return String(
                localized: "Nothing it did is left to undo",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .notInLibrary(path):
            return String(
                localized: "\((path as NSString).lastPathComponent) isn't in the library's folders",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .insideItself(path):
            return String(
                localized: "\((path as NSString).lastPathComponent) can't go inside itself",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .isRoot(path):
            return String(
                localized: "\((path as NSString).lastPathComponent) is a folder added to the library",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .failed(path, message):
            return String(
                localized: "\((path as NSString).lastPathComponent): \(message); everything it had done was put back",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .stuck(_, path, message):
            return String(
                localized: "\((path as NSString).lastPathComponent): \(message); it couldn't be put back, and waits in the journal for the next launch",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
    }
}

public extension RedlampLocalization {
    static func sensorDescription(_ canonical: String) -> String {
        let known = ["Bitmap", "Focus stack", "Small raw", "Linear DNG", "Linear RGB"]
        func sensor(_ value: String) -> String {
            known.contains(value) ? libraryTitle(value) : value
        }
        guard let stack = SensorDescriptionPresentation.focusStack(canonical) else { return sensor(canonical) }
        let title = String(
            localized: "Focus stack of \(stack.frames), \(sensor(stack.sensor))",
            table: "LibraryUI",
            bundle: bundle,
        )
        guard let failed = stack.failedFrames else { return title }
        return failed == 1
            ? String(localized: "\(title), 1 frame couldn't be read", table: "LibraryUI", bundle: bundle)
            : String(localized: "\(title), \(failed) frames couldn't be read", table: "LibraryUI", bundle: bundle)
    }
}

public extension LibraryQueryError {
    var localizedMessage: String {
        guard let presentation else { return message }
        return NamingTemplateError(
            range: range, message: message,
            presentation: .init(
                key: presentation.key,
                arguments: presentation.arguments,
                suggestion: presentation.suggestion,
            ),
        ).localizedMessage
    }
}
