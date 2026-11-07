import Foundation
import RedlampLibrary

/// Health's presentation keeps the canonical journal and activity wording in HealthWords.
enum LocalizedHealthWords {
    private static func noun(_ count: Int, _ one: String, _ many: String? = nil) -> String {
        RedlampLocalization.libraryTitle(count == 1 ? one : (many ?? one + "s"))
    }

    private static func counted(_ count: Int, _ one: String, _ many: String? = nil) -> String {
        String(
            localized: "\(HealthWords.number(count)) \(noun(count, one, many))",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    private static func things(_ check: HealthCheck, count: Int, kinds: Set<PhotoRecord.Kind>) -> String {
        switch check {
        case .duplicates: noun(count, "copy", "copies")
        case .damaged: noun(count, "damaged file")
        case .missing, .extensions: noun(count, "photo")
        case .pairs:
            switch kinds {
            case [.jpeg]: noun(count, "JPEG")
            case [.heic]: noun(count, "HEIC")
            case [.raw]: noun(count, "raw")
            default: noun(count, "half of a raw and JPEG pair", "halves of raw and JPEG pairs")
            }
        }
    }

    static func question(_ check: HealthCheck, count: Int, kinds: Set<PhotoRecord.Kind> = []) -> String {
        if case .extensions = check {
            return count == 1
                ? String(
                    localized: "Rename 1 photo to its format's extension?",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Rename \(HealthWords.number(count)) photos to their formats' extensions?",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
        }
        return String(
            localized: "Move \(HealthWords.number(count)) \(things(check, count: count, kinds: kinds)) to the Trash?",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    static func menuTitle(_ check: HealthCheck, count: Int, kinds: Set<PhotoRecord.Kind> = []) -> String {
        if case .extensions = check {
            return count == 1
                ? String(
                    localized: "Rename \(HealthWords.number(count)) Photo…",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Rename \(HealthWords.number(count)) Photos…",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
        }
        let things = things(check, count: count, kinds: kinds).split(separator: " ")
            .map { $0 == "of" || $0 == "and" ? String($0) : $0.prefix(1).uppercased() + $0.dropFirst() }
            .joined(separator: " ")
        return String(
            localized: "Move \(HealthWords.number(count)) \(things) to the Trash…",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    static func action(_ check: HealthCheck) -> String {
        if case .extensions = check {
            return String(
                localized: "Rename",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
        return ShortcutAction.moveToTrash.title
    }

    static func count(_ check: HealthCheck, count: Int, groups: Int, bytes: Int64) -> String {
        let size = ByteCountFormatter.string(fromByteCount: bytes, countStyle: .file)
        switch check {
        case .duplicates:
            return String(
                localized: "\(counted(count, "copy", "copies")) in \(counted(groups, "group")), \(size)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .damaged:
            return String(
                localized: "\(counted(count, "file")), \(size)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .pairs, .missing, .extensions:
            return String(
                localized: "\(counted(count, "photo")), \(size)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    static func what(_ check: HealthCheck) -> String {
        RedlampLocalization.libraryTitle(HealthWords.what(check))
    }

    static func undo(_ check: HealthCheck) -> String {
        RedlampLocalization.libraryTitle(HealthWords.undo(check))
    }

    static func leftOut(_ findings: HealthFindings, choosing chosen: Set<Int64> = []) -> String {
        var decided = 0
        var own = 0
        var nothing = 0
        for finding in findings.findings where !chosen.contains(finding.photo) {
            switch (finding.apart, finding.proposal) {
            case (.decided?, _): decided += 1
            case (.own?, _): own += 1
            case (nil, nil): nothing += 1
            default: break
            }
        }
        var parts: [String] = []
        if decided > 0 {
            parts.append(decided == 1
                ? String(
                    localized: "\(HealthWords.number(decided)) is rated, flagged or labelled, and a proposal never acts on a photo you've decided on",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "\(HealthWords.number(decided)) are rated, flagged or labelled, and a proposal never acts on a photo you've decided on",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ))
        }
        if own > 0 {
            parts.append(own == 1
                ? String(
                    localized: "\(HealthWords.number(own)) has an edit, keywords, a title, caption, rating, flag or label the other half doesn't",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "\(HealthWords.number(own)) have an edit, keywords, a title, caption, rating, flag or label the other half doesn't",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ))
        }
        if nothing > 0 {
            if case .extensions = findings.check {
                parts.append(nothing == 1
                    ? String(
                        localized: "\(HealthWords.number(nothing)) can't take its format's name, as it's taken in its folder",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
                    : String(
                        localized: "\(HealthWords.number(nothing)) can't take their format's name, as it's taken in their folder",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    ))
            } else {
                parts.append(String(
                    localized: "\(HealthWords.number(nothing)) can't be read for want of permission, which isn't damage",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ))
            }
        }
        guard !parts.isEmpty else { return "" }
        let listed: String = if parts.count > 1, let last = parts.last {
            String(
                localized: "\(parts.dropLast().joined(separator: "; ")); and \(last)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        } else {
            parts[0]
        }
        let total = decided + own + nothing
        return total == 1
            ? String(
                localized: "\(HealthWords.number(total)) stays where it is: \(listed).",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "\(HealthWords.number(total)) stay where they are: \(listed).",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
    }

    static func choice(_ check: HealthCheck, count: Int) -> String {
        if case .extensions = check {
            return count == 1
                ? String(
                    localized: "Also rename the selected photo listed apart",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Also rename the \(HealthWords.number(count)) selected photos listed apart",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
        }
        return count == 1
            ? String(
                localized: "Also move the selected photo listed apart",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "Also move the \(HealthWords.number(count)) selected photos listed apart",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
    }

    static func progress(_ check: HealthCheck, done: Int, total: Int) -> String {
        guard done > 0 else { return RedlampLocalization.libraryTitle(HealthWords.progress(
            check,
            done: done,
            total: total,
        )) }
        if case .extensions = check {
            return String(
                localized: "Renaming \(HealthWords.number(done)) of \(HealthWords.number(total))…",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
        return String(
            localized: "Moving \(HealthWords.number(done)) of \(HealthWords.number(total))…",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    static func planning(_ check: HealthCheck) -> String {
        RedlampLocalization.libraryTitle(HealthWords.planning(check))
    }

    static func keptAnyway(_ check: HealthCheck.Kind, photos: Int, groups: Int) -> String {
        if check == .duplicates {
            return groups == 1
                ? String(
                    localized: "Keep \(HealthWords.number(groups)) Group of Copies Anyway",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Keep \(HealthWords.number(groups)) Groups of Copies Anyway",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
        }
        return photos == 1
            ? String(
                localized: "Keep \(HealthWords.number(photos)) Photo Anyway",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "Keep \(HealthWords.number(photos)) Photos Anyway",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
    }

    static func listedAgain(photos: Int) -> String {
        photos == 1
            ? String(
                localized: "List \(HealthWords.number(photos)) Photo Again",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "List \(HealthWords.number(photos)) Photos Again",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
    }

    static func relinkOthers(_ count: Int) -> String {
        count == 1
            ? String(
                localized: "Relink the other missing photo found beside it?",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "Relink the \(HealthWords.number(count)) other missing photos found beside it?",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
    }

    static func foundBeside(_ names: [String], from folder: String, in found: String) -> String {
        let first = names.first ?? ""
        guard names.count > 1 else {
            return String(
                localized: "\(first), missing from \(folder), is in \(found) under its name, with the same content.",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
        let named = names.count == 2
            ? String(
                localized: "\(first) and \(HealthWords.number(names.count - 1)) other",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "\(first) and \(HealthWords.number(names.count - 1)) others",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        return String(
            localized: "\(named), missing from \(folder), are in \(found) under their names, with the same content.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    static func notRelinked(_ name: String) -> String {
        String(localized: "“\(name)” wasn't relinked", table: "LibraryUI", bundle: RedlampLocalization.bundle)
    }

    static func notRelinked(because problem: MissingLocation.Problem, file: String) -> String {
        String(
            localized: "The file chosen, “\(file)”, can't be it: \(RedlampLocalization.libraryTitle(problem.description)).",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    static func failure(_ error: any Error) -> String {
        switch error as? HealthError {
        case let .changed(paths):
            let names = paths.prefix(3).joined(separator: "; ")
            let more = paths.count > 3 ? String(
                localized: ", and \(HealthWords.number(paths.count - 3)) more",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : ""
            return String(
                localized: "Nothing was moved: \(names)\(more).",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .nothingToDo:
            return String(
                localized: "Nothing was moved: the check has nothing left to act on.",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        default:
            return ((error as? FileOperationError)?.localizedMessage ?? LibraryService.describe(error)) + "."
        }
    }
}
