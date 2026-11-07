import AppKit
import RedlampDesign
import RedlampDocument

/// The Photo panel (LIB-13): the active photo's file and badges, each field's name and value in a form as the system
/// lays one out (LIB-45), a value cut short whole in its tooltip.
final class PhotoPanelView: PanelStackView {
    private let model: EditorModel
    private var values: [Field: NSTextField] = [:]
    private var tracker: Tracker?

    private enum Field: CaseIterable {
        case name, folder, size, modified, rating, flag, label, marked, edited

        var title: String {
            switch self {
            case .name: String(localized: "File Name", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .folder: String(localized: "Folder", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .size: String(localized: "File Size", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .modified: String(localized: "Modified", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .rating: String(localized: "Rating", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .flag: String(localized: "Flag", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .label: String(localized: "Label", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .marked: String(localized: "Marked", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            case .edited: String(localized: "Edited", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            }
        }
    }

    init(model: EditorModel) {
        self.model = model
        super.init(spacing: 0)
        setAccessibilityIdentifier("photo")
        var rows: [(label: String?, control: NSView)] = []
        for field in Field.allCases {
            let value = PanelControls.label("—")
            value.lineBreakMode = field == .name || field == .folder ? .byTruncatingMiddle : .byTruncatingTail
            value.setAccessibilityIdentifier("photo.\(field)")
            values[field] = value
            rows.append((field.title, value))
        }
        let form = PanelControls.form(rows)
        form.rowSpacing = 5
        form.row(at: Field.allCases.firstIndex(of: .rating) ?? 0).topPadding = 6
        addFullWidth(form)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        tracker?.cancel()
        tracker = nil
        guard window != nil else { return }
        tracker = Tracker { [weak self] in
            guard let self else { return }
            _ = model.library.revision
            let library = model.library
            let item = model.activeAddress.flatMap(library.index(of:)).map { library.items[$0] }
            for field in Field.allCases {
                guard let value = values[field] else { continue }
                let text = item.map { Self.value(field, of: $0) } ?? "—"
                if value.stringValue != text {
                    value.stringValue = text
                    value.toolTip = text
                }
            }
        }
    }

    private static func value(_ field: Field, of item: LibraryItem) -> String {
        let metadata = item.metadata
        switch field {
        case .name: return item.name
        case .folder: return URL(fileURLWithPath: item.folderPath).lastPathComponent
        case .size: return ByteCountFormatter.string(fromByteCount: item.size, countStyle: .file)
        case .modified: return item.modified.formatted(date: .abbreviated, time: .shortened)
        case .rating: return metadata.rating > 0 ? String(repeating: "★", count: metadata.rating) : String(
                localized: "None",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .flag: return metadata.flag.map { $0 == .pick ? String(
                localized: "Pick",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : String(localized: "Rejected", table: "LibraryUI", bundle: RedlampLocalization.bundle) } ?? String(
                localized: "None",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .label: return metadata.label.map { libraryPanelText($0.rawValue.capitalized) } ?? metadata
            .customLabel ?? String(
                localized: "None",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        case .marked: return metadata.mark ? String(
                localized: "Yes",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : String(localized: "No", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .edited: return item.hasEdits ? String(
                localized: "Yes",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : String(localized: "No", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        }
    }
}

/// Known built-in presentation labels only; user metadata and custom labels pass through unchanged.
func libraryPanelText(_ canonical: String) -> String {
    RedlampLocalization.bundle.localizedString(forKey: canonical, value: canonical, table: "LibraryUI")
}
