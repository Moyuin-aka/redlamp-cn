import Foundation
import RedlampLibrary

/// What the grid draws on a photo of a Library Health check's list (LIB-40): the check's proposal for it, drawn
/// apart from the user's own flags and never written as one, and what the check found, in a word for the cell's
/// badge and in a sentence for its tooltip and VoiceOver.
struct HealthMark: Hashable, Sendable {
    enum Proposal: Hashable, Sendable {
        /// The check's batch moves it to the Trash.
        case trash
        /// The copy its duplicate group keeps.
        case keep
        /// The check's batch renames it.
        case rename
        /// Listed apart: the batch leaves it out unless the user chooses it.
        case leftOut
        /// The check proposes nothing for it.
        case none
    }

    let finding: HealthFinding
    let proposal: Proposal
    /// The badge's word: "To Trash", "Keep", "Left Out", "Empty", "→ .heic".
    let word: String
    /// A file of the folder shown, rather than of a check's list (`init(unreadable:)`).
    let isInFolder: Bool

    /// Framed as a proposal the check's batch carries out.
    var isFramed: Bool {
        proposal == .trash || proposal == .rename
    }

    /// What's wrong with it is that Redlamp may not read it, so nothing is proposed for it.
    var isForbidden: Bool {
        guard case let .damage(damage) = finding.reason else { return false }
        return damage.isForbidden
    }

    /// A file of the folder shown that can't be read (LIB-40): what's wrong in its word, "Unreadable" or "No Access",
    /// and nothing drawn as proposed, since no check's batch is shown with it; `finding` says what's wrong.
    init(unreadable finding: HealthFinding) {
        self.finding = finding
        (proposal, word, isInFolder) = (
            .none,
            Self.damageWord(finding) ?? String(
                localized: "Unreadable",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
            true,
        )
    }

    init(_ finding: HealthFinding) {
        self.finding = finding
        isInFolder = false
        let damage = Self.damageWord(finding)
        if finding.apart != nil {
            (proposal, word) = (
                .leftOut,
                damage ?? String(localized: "Left Out", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            )
            return
        }
        switch finding.proposal {
        case .trash: (proposal, word) = (
                .trash,
                damage ?? String(localized: "To Trash", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            )
        case .keep: (proposal, word) = (
                .keep,
                String(localized: "Keep", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            )
        case let .rename(name): (proposal, word) = (.rename, "→ ." + (name as NSString).pathExtension)
        case nil:
            switch finding.reason {
            case .wrongExtension: (proposal, word) = (
                    .none,
                    String(localized: "Name Taken", table: "LibraryUI", bundle: RedlampLocalization.bundle),
                )
            case .missing, .notInPhotos: (proposal, word) = (
                    .none,
                    String(localized: "Missing", table: "LibraryUI", bundle: RedlampLocalization.bundle),
                )
            default: (proposal, word) = (
                    .none,
                    damage ?? String(localized: "Found", table: "LibraryUI", bundle: RedlampLocalization.bundle),
                )
            }
        }
    }

    /// What the check found and what it proposes, in a sentence: "the JPEG beside IMG_1.ARW: to the Trash, and
    /// IMG_1.ARW stays".
    var sentence: String {
        let reason = Self.reason(finding.reason)
        switch proposal {
        case .trash:
            guard case let .pairHalf(_, kept) = finding.reason else { return String(
                localized: "\(reason): to the Trash",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) }
            return String(
                localized: "\(reason): to the Trash, and \(kept) stays",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .keep:
            return reason
        case .rename:
            return String(
                localized: "\(reason): renamed \(finding.proposal?.renamed ?? "")",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .leftOut:
            let why: String
            if case let .own(decisions)? = finding.apart {
                let names = decisions.map { decision in
                    switch decision {
                    case .edit: String(localized: "edit", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    case .keywords: String(
                            localized: "keywords",
                            table: "LibraryUI",
                            bundle: RedlampLocalization.bundle,
                        )
                    case .title: String(localized: "title", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    case .caption: String(localized: "caption", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    case .rating: String(localized: "rating", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    case .flag: String(localized: "flag", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    case .label: String(localized: "label", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    }
                }
                let listed = names.count > 1
                    ? String(
                        localized: "\(names.dropLast().joined(separator: ", ")) and \(names.last ?? "")",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
                    : names.first ?? ""
                why = String(
                    localized: "it has its own \(listed)",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            } else {
                why = String(
                    localized: "it's rated, flagged or labelled",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            }
            return String(
                localized: "\(reason): left out of the batch, as \(why)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .none where isInFolder:
            return reason
        case .none:
            switch finding.reason {
            case .wrongExtension:
                return String(
                    localized: "\(reason): nothing is proposed, as its format's name is taken in its folder",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            case .missing:
                return String(
                    localized: "\(reason): Locate… finds it again, and Remove from Library takes it out",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            case .notInPhotos:
                return String(
                    localized: "\(reason): Remove from Library takes it out, and Photos isn't changed",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            default:
                return String(
                    localized: "\(reason): nothing is proposed, as it isn't damaged",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            }
        }
    }

    private static func reason(_ reason: HealthReason) -> String {
        switch reason {
        case let .duplicate(path): return String(
                localized: "byte-identical to \(path)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .keeper(keeper):
            let explanation: String = switch keeper.reason {
            case .onlyEditedOrRated: String(
                    localized: "the only copy edited or rated",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            case .oldest:
                keeper.editedOrRated > 1
                    ? String(
                        localized: "the oldest of the \(keeper.editedOrRated) edited or rated copies",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
                    : String(localized: "the oldest", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .shortestPath:
                keeper.editedOrRated > 1
                    ? String(
                        localized: "the shortest path of the oldest of the \(keeper.editedOrRated) edited or rated copies",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
                    : String(
                        localized: "the shortest path of the oldest",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
            }
            return String(
                localized: "the copy kept: \(explanation)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .pairHalf(kind, kept):
            let name = switch kind {
            case .raw: String(localized: "raw", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .jpeg: "JPEG"
            case .heic: "HEIC"
            case .tiff: "TIFF"
            case .png: "PNG"
            case .other: String(localized: "file", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            }
            return String(
                localized: "the \(name) beside \(kept)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .damage(damage):
            switch damage {
            case let .unreadable(message):
                return message.isEmpty
                    ? String(localized: "can't be read", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                    : String(
                        localized: "can't be read: \(message)",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
            case .empty: return String(localized: "empty", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .unrecognised: return String(
                    localized: "doesn't start as any image does",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            case .endsEarly(missing: nil): return String(
                    localized: "ends before its data does",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            case let .endsEarly(missing?):
                let size = ByteCountFormatter.string(fromByteCount: missing, countStyle: .file)
                return String(
                    localized: "ends \(size) before its data does",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            }
        case let .missing(folder, since):
            if let since {
                let time = time(since)
                return String(
                    localized: "gone from \(folder) since \(time)",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            }
            return String(localized: "gone from \(folder)", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case let .notInPhotos(since):
            if let since {
                let time = time(since)
                return String(
                    localized: "no longer in Apple Photos since \(time)",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            }
            return String(
                localized: "no longer in Apple Photos",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case let .wrongExtension(ext, format): return String(
                localized: "named .\(ext), holds \(format.title)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    private static func time(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter.string(from: date)
    }

    /// A damaged file's damage in a word: the badge says what's wrong with it, and its frame whether it's proposed.
    private static func damageWord(_ finding: HealthFinding) -> String? {
        guard case let .damage(damage) = finding.reason else { return nil }
        switch damage {
        case .unreadable: return damage.isForbidden ? String(
                localized: "No Access",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : String(localized: "Unreadable", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .empty: return String(localized: "Empty", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .unrecognised: return String(
                localized: "Not an Image",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .endsEarly: return String(localized: "Ends Early", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        }
    }
}
