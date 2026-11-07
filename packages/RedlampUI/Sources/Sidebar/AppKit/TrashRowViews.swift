import AppKit
import RedlampDesign

/// The Folders panel's Recently Trashed row (LIB-26), after the folders while the library is open.
struct TrashRow: Equatable {
    /// How many photos it holds; nil until the library has looked.
    let count: Int?
    /// It's the source shown.
    let isOpen: Bool
}

/// What the Folders panel says of Recently Trashed: its help, and shown empty, the line under it.
@_spi(Harness) public enum RecentlyTrashedText {
    public static let help = String(
        localized: "The photos Redlamp moved to the Trash that are still there. Put Back (⌘⌫) puts them where they were, with their edits; emptying the Trash removes them for good.",
        table: "Develop",
        bundle: RedlampLocalization.bundle,
    )
    public static let empty = String(
        localized: "Photos Redlamp moves to the Trash show here until it's emptied",
        table: "Develop",
        bundle: RedlampLocalization.bundle,
    )
}

extension SidebarCellView {
    /// Recently Trashed's icon, name and count.
    static func trashDecoration(_ row: TrashRow) -> FolderDecoration {
        let title = String(localized: "Recently Trashed", table: "Develop", bundle: RedlampLocalization.bundle)
        let description = title + (row.count.map { ", " + photos($0) } ?? "")
        return FolderDecoration(
            name: title,
            nameTone: row.isOpen ? .emphasized : .primary,
            help: RecentlyTrashedText.help,
            accessibilityLabel: row.isOpen ? String(
                localized: "\(description), open",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : description,
            symbol: row.isOpen ? "trash.fill" : "trash",
            iconTone: .primary,
            count: row.count?.formatted(),
        )
    }
}
