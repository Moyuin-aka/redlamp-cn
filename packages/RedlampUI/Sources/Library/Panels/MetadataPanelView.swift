import AppKit
import RedlampDesign
import RedlampDocument
import RedlampLibrary
import UniformTypeIdentifiers

/// The Metadata panel (LIB-22): IPTC Core's fields of the photos selected, a field they don't all share shown
/// as mixed, each edited on every one of them as one change with Undo; metadata presets applied, made, edited
/// and deleted; and the capture time, edited with Edit Capture Time…. The fields are a form as the system lays
/// one out (LIB-45), in groups: what the photos show, who made them and owns them, where they were taken, and
/// when; Tab and Shift-Tab go from field to field. While the active photo is a version (LIB-48), Lightroom Classic's
/// Copy Name comes first: the version's name, which typing in renames it.
final class MetadataPanelView: PanelStackView, NSTextFieldDelegate {
    private let model: EditorModel
    private let panels: LibraryPanels
    private let summary = PanelControls.note("")
    private let presets = NSPopUpButton(frame: .zero, pullsDown: true)
    let copyName = PanelControls.field()
    private(set) var copyNameRow: NSGridRow?
    /// The version Copy Name shows, which it renames.
    private(set) var copyNameVersion: PhotoAddress?
    private var fields: [MetadataPreset.Field: NSTextField] = [:]
    private let captured = PanelControls.label("—")
    private let editTime: NSButton
    private var trackers: [Tracker] = []

    /// The fields in the panel's order, each group's first set apart from the one before it; a field no group names
    /// in one of its own at the end.
    private static let groups: [[MetadataPreset.Field]] = {
        let named: [[MetadataPreset.Field]] = [
            [.title, .caption], [.creator, .copyright], [.sublocation, .city, .state, .country, .countryCode],
        ]
        let rest = MetadataPreset.Field.allCases.filter { field in !named.contains { $0.contains(field) } }
        return rest.isEmpty ? named : named + [rest]
    }()

    init(model: EditorModel, panels: LibraryPanels) {
        self.model = model
        self.panels = panels
        editTime = PanelControls.button(
            String(localized: "Edit…", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            identifier: "metadata.editCaptureTime",
        ) {
            _ = model.perform(.editCaptureTime)
        }
        super.init(spacing: 10)
        setAccessibilityIdentifier("metadata")
        presets.controlSize = .regular
        presets.font = PanelControls.font
        presets.setAccessibilityIdentifier("metadata.presets")
        copyName.delegate = self
        copyName.setAccessibilityIdentifier("metadata.copyName")
        var rows: [(label: String?, control: NSView)] = [
            (String(localized: "Preset", table: "LibraryUI", bundle: RedlampLocalization.bundle), presets),
            (String(localized: "Copy Name", table: "LibraryUI", bundle: RedlampLocalization.bundle), copyName),
        ]
        var starts = [1]
        for group in Self.groups {
            starts.append(rows.count)
            for field in group {
                let text = PanelControls.field()
                text.delegate = self
                text.setAccessibilityIdentifier("metadata.\(field.rawValue)")
                fields[field] = text
                rows.append((Self.title(of: field), text))
            }
        }
        starts.append(rows.count)
        captured.font = PanelControls.font
        captured.lineBreakMode = .byTruncatingTail
        rows.append((
            String(localized: "Capture Time", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            captured,
        ))
        rows.append((nil, editTime))
        let form = PanelControls.form(rows)
        for start in starts {
            form.row(at: start).topPadding = 8
        }
        copyNameRow = form.row(at: 1)
        copyNameRow?.isHidden = true
        form.cell(for: editTime)?.xPlacement = .leading
        let ordered = [copyName] + Self.groups.joined().compactMap { fields[$0] }
        for (field, next) in zip(ordered, ordered.dropFirst() + ordered.prefix(1)) {
            field.nextKeyView = next
        }
        addFullWidth(summary)
        addFullWidth(form)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    static func title(of field: MetadataPreset.Field) -> String {
        switch field {
        case .title: String(localized: "Title", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .caption: String(localized: "Caption", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .creator: String(localized: "Creator", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .copyright: String(localized: "Copyright", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .sublocation: String(localized: "Sublocation", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .city: String(localized: "City", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .state: String(localized: "State", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .country: String(localized: "Country", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        case .countryCode: String(localized: "ISO Code", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        }
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        trackers.forEach { $0.cancel() }
        trackers = []
        guard window != nil else { return }
        trackers = [
            Tracker { [weak self] in
                guard let self else { return }
                show(panels.selection)
            },
            Tracker { [weak self] in
                guard let self else { return }
                showPresets(panels.presets)
            },
            Tracker { [weak self] in
                guard let self else { return }
                showCopyName(of: model.activeVersion)
            },
        ]
    }

    /// Copy Name shows `version`'s name, its row hidden for no version.
    private func showCopyName(of version: PhotoAddress?) {
        let name = version.flatMap(model.versionName(of:))
        if let copyNameRow, copyNameRow.isHidden != (name == nil) {
            copyNameRow.isHidden = name == nil
            rowsChanged()
        }
        // The field being typed in keeps what's typed, and the version it renames.
        guard copyName.currentEditor() == nil else { return }
        copyNameVersion = name == nil ? nil : version
        Self.set(copyName, to: name ?? "")
    }

    /// The selection's fields, each control set only when what it shows changes: a held arrow key shows another
    /// photo every few frames, and setting a field, even to what it has, measures and lays it out again.
    private func show(_ selection: PanelSelection) {
        Self.set(summary, to: KeywordingPanelView.summary(of: selection))
        let enabled = selection.isAvailable && !selection.ids.isEmpty
        for (field, text) in fields {
            if text.isEnabled != enabled {
                text.isEnabled = enabled
            }
            // The field being typed in keeps what's typed.
            guard text.currentEditor() == nil else { continue }
            let (value, placeholder): (String, String?) = switch selection.fields[field] {
            case let .same(value): (value, nil)
            case .mixed: ("", String(localized: "Mixed", table: "LibraryUI", bundle: RedlampLocalization.bundle))
            case .none: ("", nil)
            }
            Self.set(text, to: value)
            if text.placeholderString != placeholder {
                text.placeholderString = placeholder
            }
        }
        if presets.isEnabled != selection.isAvailable {
            presets.isEnabled = selection.isAvailable
        }
        if editTime.isEnabled != enabled {
            editTime.isEnabled = enabled
        }
        Self.set(captured, to: Self.describe(selection.fields))
        let whole = selection.fields.captured.map { range in
            range.lowerBound == range.upperBound ? CaptureTimeChange.describe(time: range.lowerBound) : String(
                localized: "\(CaptureTimeChange.describe(time: range.lowerBound)) to \(CaptureTimeChange.describe(time: range.upperBound))",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
        if captured.toolTip != whole {
            captured.toolTip = whole
        }
    }

    /// Gives `field` `text` unless it has it.
    static func set(_ field: NSTextField, to text: String) {
        if field.stringValue != text {
            field.stringValue = text
        }
    }

    /// `2007-06-01 15:30:00`, or the first and last when they differ, the last's day left out when it's the first's,
    /// or None.
    static func describe(_ fields: SelectionFields) -> String {
        guard let range = fields.captured else { return fields.photos == 0 ? "—" : String(
            localized: "None",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ) }
        let first = CaptureTimeChange.describe(time: range.lowerBound)
        guard range.lowerBound != range.upperBound else { return first }
        let last = CaptureTimeChange.describe(time: range.upperBound)
        let day = first.prefix { $0 != " " }
        return "\(first) – " + (last.hasPrefix(day + " ") ? String(last.dropFirst(day.count + 1)) : last)
    }

    private func showPresets(_ all: [MetadataPreset]) {
        presets.removeAllItems()
        presets.addItem(withTitle: String(
            localized: "Apply a Preset",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ))
        for preset in all {
            let item = ClosureMenuItem(title: preset.name) { [weak panels] in _ = panels?.apply(preset) }
            presets.menu?.addItem(item)
        }
        presets.menu?.addItem(.separator())
        presets.menu?.addItem(ClosureMenuItem(title: String(
            localized: "New Preset from These Fields…",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )) { [weak self] in
            self?.editPresets(starting: self?.presetFromFields())
        })
        presets.menu?
            .addItem(ClosureMenuItem(title: String(
                localized: "Edit Presets…",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )) { [weak self] in self?.editPresets(starting: nil) })
        presets.menu?.addItem(ClosureMenuItem(title: String(
            localized: "Edit Code Replacements…",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )) { [weak self] in
            guard let self else { return }
            PanelSheets.editCodeReplacements(model: model)
        })
    }

    /// A preset ticking the fields the photos share, replacing.
    private func presetFromFields() -> MetadataPreset {
        var preset = MetadataPreset(
            name: String(localized: "Untitled Preset", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            fields: [:],
        )
        for field in MetadataPreset.Field.allCases {
            if let text = panels.selection.fields[field].text {
                preset.fields[field] = MetadataPreset.Entry(text)
            }
        }
        return preset
    }

    private func editPresets(starting preset: MetadataPreset?) {
        PanelSheets.editPresets(model: model, starting: preset)
    }

    // MARK: - Editing

    func controlTextDidEndEditing(_ notification: Notification) {
        guard let text = notification.object as? NSTextField else { return }
        if text === copyName {
            return renameVersion(to: text.stringValue)
        }
        guard let field = fields.first(where: { $0.value === text })?.key else { return }
        if case .mixed = panels.selection.fields[field], text.stringValue.isEmpty {
            return
        }
        panels.set(field, to: text.stringValue)
    }

    /// Gives the version Copy Name shows the name `typed`; a name that changes nothing, such as an empty one, gives
    /// the field its name back.
    private func renameVersion(to typed: String) {
        guard let version = copyNameVersion, !model.renameVersion(version, to: typed) else { return }
        Self.set(copyName, to: model.versionName(of: version) ?? "")
    }
}

/// The sheets the Library's panels open: Edit Capture Time (the Photo menu's too), the metadata presets and the
/// code replacements.
@MainActor
enum PanelSheets {
    /// The library's code replacements, kept as Photo Mechanic keeps them: a line a code, a tab and its text, more
    /// tabs giving it more texts, so `\code\` in a field or a preset becomes its text and `\code#2\` its second;
    /// written in the library's definitions as they're typed, or taken from a file of them.
    static func editCodeReplacements(model: EditorModel) {
        let panels = model.libraryPanels
        let sheet = PanelSheet(
            title: String(localized: "Code Replacements", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            model: model,
        )
        let editor = CodeReplacementsEditor(text: panels.codeReplacementsText)
        let importFile = PanelControls.button(
            String(localized: "Import File…", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            identifier: "codes.import",
        ) { [weak sheet] in
            guard let window = sheet?.window else { return }
            editor.importFile(over: window)
        }
        sheet.add(
            nil,
            NSTextField(labelWithString: String(
                localized: "A line for each code: the code, a tab, then its text.",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )),
        )
        sheet.add(nil, editor.scroll)
        sheet.add(nil, editor.summary)
        sheet.add(String(localized: "Try:", table: "LibraryUI", bundle: RedlampLocalization.bundle), editor.trial)
        sheet.add(nil, editor.expansion)
        sheet.leadingButtons = [importFile]
        sheet.begin(
            button: String(localized: "Save", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            first: editor.text,
            lines: true,
        ) {
            let text = editor.text.string
            Task { _ = await panels.saveCodeReplacements(text) }
            return true
        }
    }

    /// Photo › Edit Capture Time…: the photos selected shifted by an amount, the active photo given a time and
    /// the others shifted by as much, or the camera's time zone given to them all, as one change with Undo. False
    /// when there's no window to show it on.
    @discardableResult
    static func editCaptureTime(model: EditorModel) -> Bool {
        let panels = model.libraryPanels
        guard !panels.selection.ids.isEmpty else { return false }
        let sheet = PanelSheet(
            title: String(localized: "Edit Capture Time", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            model: model,
        )
        let shift = NSButton(
            radioButtonWithTitle: String(
                localized: "Shift every photo by",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
            target: nil,
            action: nil,
        )
        shift.state = .on
        shift.setAccessibilityIdentifier("captureTime.shift")
        let set = NSButton(
            radioButtonWithTitle: String(
                localized: "Set the active photo to, shifting the others alike",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
            target: nil,
            action: nil,
        )
        set.setAccessibilityIdentifier("captureTime.set")
        let zone = NSButton(
            radioButtonWithTitle: String(
                localized: "Set the camera's time zone of every photo to",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
            target: nil,
            action: nil,
        )
        zone.setAccessibilityIdentifier("captureTime.zone")
        let radios = RadioGroup([shift, set, zone])
        let sign = NSPopUpButton()
        sign.addItems(withTitles: ["+", "−"])
        sign.setAccessibilityIdentifier("captureTime.sign")
        let parts = ["hours", "minutes", "seconds"].map { unit -> NSTextField in
            let field = NSTextField(string: "0")
            field.alignment = .right
            field.widthAnchor.constraint(equalToConstant: 44).isActive = true
            field.setAccessibilityIdentifier("captureTime.\(unit)")
            field.setAccessibilityLabel(libraryPanelText(unit))
            return field
        }
        let amount = NSStackView(views: [
            sign, parts[0], NSTextField(labelWithString: String(
                localized: "h",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )), parts[1], NSTextField(labelWithString: String(
                localized: "min",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )), parts[2],
            NSTextField(labelWithString: String(
                localized: "s",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )),
        ])
        let picker = NSDatePicker()
        picker.datePickerStyle = .textFieldAndStepper
        picker.datePickerElements = [.yearMonthDay, .hourMinuteSecond]
        picker.timeZone = TimeZone(secondsFromGMT: 0)
        picker.dateValue = panels.selection.fields.captured?.lowerBound ?? Date()
        picker.setAccessibilityIdentifier("captureTime.date")
        let zones = NSPopUpButton()
        zones.setAccessibilityIdentifier("captureTime.zones")
        let filesZone = NSMenuItem(
            title: String(
                localized: "As Each Photo's File Records",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
            action: nil,
            keyEquivalent: "",
        )
        zones.menu?.addItem(filesZone)
        zones.menu?.addItem(.separator())
        for offset in CaptureZones.inUse {
            let item = NSMenuItem(title: CaptureTimeChange.describe(zone: offset), action: nil, keyEquivalent: "")
            item.representedObject = offset
            zones.menu?.addItem(item)
        }
        CaptureZones.select(TimeZone.current.secondsFromGMT(), in: zones)
        let zoneNote = NSTextField(labelWithString: "")
        zoneNote.textColor = .secondaryLabelColor
        zoneNote.setAccessibilityIdentifier("captureTime.zoneNote")
        Task {
            guard let shown = await panels.activeCaptureZone() else { return }
            zoneNote.stringValue = CaptureZones.describe(shown)
            if let offset = shown.shown {
                CaptureZones.select(offset, in: zones)
            }
        }
        sheet.add(nil, shift)
        sheet.add(String(localized: "By:", table: "LibraryUI", bundle: RedlampLocalization.bundle), amount)
        sheet.add(nil, set)
        sheet.add(String(localized: "To:", table: "LibraryUI", bundle: RedlampLocalization.bundle), picker)
        sheet.add(nil, zone)
        sheet.add(String(localized: "Zone:", table: "LibraryUI", bundle: RedlampLocalization.bundle), zones)
        sheet.add(nil, zoneNote)
        sheet.add(
            nil,
            NSTextField(labelWithString: String(
                localized: "Times are the camera's clock. Photos' files are never changed.",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )),
        )
        return sheet.begin(
            button: String(localized: "Change", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            first: parts[0],
        ) {
            _ = radios
            if set.state == .on {
                return panels.setCaptureTime(picker.dateValue)
            }
            if zone.state == .on {
                return panels.setCaptureZone(zones.selectedItem?.representedObject as? Int)
            }
            let values = parts.map { Int($0.stringValue.trimmingCharacters(in: .whitespaces)) ?? 0 }
            let seconds = (values[0] * 3600 + values[1] * 60 + values[2]) * (sign.indexOfSelectedItem == 1 ? -1 : 1)
            return seconds == 0 || panels.shiftCaptureTime(by: seconds)
        }
    }

    /// The metadata presets: each ticks fields, each field's text replacing, appending to or prefixing what a
    /// photo has. Starting from `preset`, or the first the library keeps.
    static func editPresets(model: EditorModel, starting preset: MetadataPreset?) {
        let panels = model.libraryPanels
        let sheet = PanelSheet(
            title: String(localized: "Metadata Presets", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            model: model,
        )
        let existing = panels.presets
        let chooser = NSPopUpButton()
        chooser.addItems(withTitles: existing.map(\.name))
        if preset != nil || existing.isEmpty {
            chooser.addItem(withTitle: preset?.name ?? String(
                localized: "Untitled Preset",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ))
        }
        chooser.setAccessibilityIdentifier("presets.chooser")
        let name = NSTextField(string: "")
        name.setAccessibilityIdentifier("presets.name")
        name.widthAnchor.constraint(equalToConstant: 240).isActive = true
        sheet.add(String(localized: "Preset:", table: "LibraryUI", bundle: RedlampLocalization.bundle), chooser)
        sheet.add(String(localized: "Name:", table: "LibraryUI", bundle: RedlampLocalization.bundle), name)
        var built: [MetadataPreset.Field: PresetRow] = [:]
        for field in MetadataPreset.Field.allCases {
            built[field] = PresetRow(field)
        }
        // Each field's box, text and mode in a column of their own, so the texts and modes line up.
        let rows = NSGridView(views: MetadataPreset.Field.allCases.compactMap { built[$0] }.map { row in
            [row.tick, row.text, row.mode]
        })
        rows.rowSpacing = 6
        rows.columnSpacing = 8
        rows.rowAlignment = .firstBaseline
        sheet.add(nil, rows)
        let editor = PresetEditor(
            name: name, rows: built, editing: preset ?? existing.first ?? MetadataPreset(
                name: String(localized: "Untitled Preset", table: "LibraryUI", bundle: RedlampLocalization.bundle),
                fields: [:],
            ),
        )
        editor.load(editor.editing)
        chooser.selectItem(withTitle: editor.editing.name)
        let choose = ClosureTarget {
            if let chosen = existing.first(where: { $0.name == chooser.titleOfSelectedItem }) {
                editor.load(chosen)
            }
        }
        chooser.target = choose
        chooser.action = #selector(ClosureTarget.run)
        let delete = PanelControls.button(
            String(localized: "Delete Preset", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            identifier: "presets.delete",
        ) {
            let doomed = editor.editing.name
            Task { _ = await panels.deletePreset(named: doomed) }
            sheet.end()
        }
        delete.isEnabled = existing.contains { $0.name == editor.editing.name }
        sheet.leadingButtons = [delete]
        sheet.begin(
            button: String(localized: "Save", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            first: name,
        ) {
            _ = choose
            guard let saved = editor.preset() else { return false }
            let replacing = existing.contains { $0.name == editor.editing.name } ? editor.editing.name : nil
            Task { _ = await panels.save(saved, replacing: replacing) }
            return true
        }
    }
}

/// The code replacements sheet's text, as Photo Mechanic's tab-separated files hold it, with the codes it makes and
/// the lines that aren't codes said as it's typed, and a text tried against them.
@MainActor
final class CodeReplacementsEditor: NSObject, NSTextViewDelegate, NSTextFieldDelegate {
    private static let size = NSSize(width: 480, height: 220)
    let text = NSTextView(frame: NSRect(origin: .zero, size: CodeReplacementsEditor.size))
    let scroll = OverlayScrollView()
    let summary = NSTextField(wrappingLabelWithString: "")
    let trial = NSTextField()
    let expansion = NSTextField(labelWithString: "")

    init(text written: String) {
        super.init()
        let style = NSMutableParagraphStyle()
        style.tabStops = []
        style.defaultTabInterval = 112
        let font = NSFont.monospacedSystemFont(ofSize: 12, weight: .regular)
        text.font = font
        text.defaultParagraphStyle = style
        text.typingAttributes = [.font: font, .paragraphStyle: style, .foregroundColor: NSColor.textColor]
        text.isRichText = false
        text.allowsUndo = true
        text.isAutomaticQuoteSubstitutionEnabled = false
        text.isAutomaticDashSubstitutionEnabled = false
        text.isAutomaticTextReplacementEnabled = false
        text.isAutomaticSpellingCorrectionEnabled = false
        text.isContinuousSpellCheckingEnabled = false
        text.minSize = NSSize(width: 0, height: Self.size.height)
        text.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: .greatestFiniteMagnitude)
        text.isVerticallyResizable = true
        text.isHorizontallyResizable = false
        text.autoresizingMask = [.width]
        text.textContainer?.containerSize = NSSize(width: Self.size.width, height: .greatestFiniteMagnitude)
        text.textContainer?.widthTracksTextView = true
        text.string = written
        text.delegate = self
        text.setAccessibilityIdentifier("codes.text")
        scroll.documentView = text
        scroll.borderType = .bezelBorder
        scroll.widthAnchor.constraint(equalToConstant: Self.size.width).isActive = true
        scroll.heightAnchor.constraint(equalToConstant: Self.size.height).isActive = true
        summary.preferredMaxLayoutWidth = Self.size.width
        summary.textColor = .secondaryLabelColor
        summary.setAccessibilityIdentifier("codes.summary")
        trial.placeholderString = #"\code\, \code#2\"#
        trial.delegate = self
        trial.setAccessibilityIdentifier("codes.try")
        trial.widthAnchor.constraint(equalToConstant: 300).isActive = true
        expansion.textColor = .secondaryLabelColor
        expansion.setAccessibilityIdentifier("codes.expansion")
        update()
    }

    func textDidChange(_: Notification) {
        update()
    }

    func controlTextDidChange(_: Notification) {
        update()
    }

    private func update() {
        summary.stringValue = Self.describe(text.string)
        let tried = trial.stringValue
        expansion.stringValue = tried.isEmpty ? "" : String(
            localized: "Becomes: \(CodeReplacements(text: text.string).expanded(tried))",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    /// `12 codes; line 4 isn't one: a code, a tab and its text, each code once.`
    static func describe(_ text: String) -> String {
        let count = CodeReplacements(text: text).codes.count
        let ignored = CodeReplacements.ignoredLines(in: text)
        let summary = count == 0 ? String(
            localized: "No codes yet",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ) : count == 1 ? String(localized: "1 code", table: "LibraryUI", bundle: RedlampLocalization.bundle) : String(
            localized: "\(count.formatted()) codes",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
        guard !ignored.isEmpty else { return summary + "." }
        let lines = ListFormatter.localizedString(byJoining: ignored.map(String.init))
        return String(
            localized: "\(summary); lines \(lines) are not valid: a code, a tab and its text, each code once.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    /// Puts a file of code replacements, Photo Mechanic's, in place of the text, which Undo gives back.
    func importFile(over window: NSWindow) {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = false
        panel.allowedContentTypes = [.plainText, .tabSeparatedText]
        panel.message = String(
            localized: "Choose a file of code replacements: a code, a tab and its text on each line",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
        panel.beginSheetModal(for: window) { response in
            MainActor.assumeIsolated { [self] in
                guard response == .OK, let url = panel.url else { return }
                Task { [weak self] in
                    let read = await Task.detached { try? CodeReplacements.text(contentsOf: url) }.value
                    guard let self, let read else { return }
                    let whole = NSRange(location: 0, length: (text.string as NSString).length)
                    if text.shouldChangeText(in: whole, replacementString: read) {
                        text.replaceCharacters(in: whole, with: read)
                        text.didChangeText()
                    }
                }
            }
        }
    }
}

/// The time zones Edit Capture Time offers the camera's clock (LIB-22).
@MainActor
enum CaptureZones {
    /// Every zone a clock is set to somewhere, at standard time or at daylight time this year: from −12:00 to
    /// +14:00, half and quarter hours among them.
    static let inUse: [Int] = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? calendar.timeZone
        let year = calendar.component(.year, from: Date())
        let days = [1, 7].compactMap { calendar.date(from: DateComponents(year: year, month: $0, day: 15)) }
        var offsets = Set<Int>()
        for identifier in TimeZone.knownTimeZoneIdentifiers {
            guard let zone = TimeZone(identifier: identifier) else { continue }
            for day in days {
                offsets.insert(zone.secondsFromGMT(for: day))
            }
        }
        return offsets.filter(PhotoMetadata.captureOffsets.contains).sorted()
    }()

    /// Chooses `offset` in `menu`, the zones the sheet offers, or the nearest it offers.
    static func select(_ offset: Int, in menu: NSPopUpButton) {
        let items = menu.itemArray.filter { $0.representedObject is Int }
        let nearest = items.min { first, second in
            abs((first.representedObject as? Int ?? 0) - offset) < abs((second.representedObject as? Int ?? 0) - offset)
        }
        if let nearest {
            menu.select(nearest)
        }
    }

    /// `The active photo's camera: UTC+09:00, given in Redlamp; its file records UTC+01:00.`
    static func describe(_ zone: PanelCaptureZone) -> String {
        guard let shown = zone.shown else { return String(
            localized: "The active photo's file records no zone.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ) }
        let shownZone = CaptureTimeChange.describe(zone: shown)
        guard shown != zone.file else { return String(
            localized: "The active photo's camera: \(shownZone), as its file records.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ) }
        if let file = zone.file {
            return String(
                localized: "The active photo's camera: \(shownZone), given in Redlamp; its file records \(CaptureTimeChange.describe(zone: file)).",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        }
        return String(
            localized: "The active photo's camera: \(shownZone), given in Redlamp; its file records none.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }
}

/// A field's row in the presets sheet: ticked or not, its text, and what the text does.
@MainActor
final class PresetRow {
    static let modes: [MetadataPreset.Mode] = [.replace, .append, .prefix]
    let tick: NSButton
    let text = NSTextField(string: "")
    let mode = NSPopUpButton()

    init(_ field: MetadataPreset.Field) {
        tick = NSButton(checkboxWithTitle: MetadataPanelView.title(of: field), target: nil, action: nil)
        tick.setAccessibilityIdentifier("presets.\(field.rawValue).tick")
        text.setAccessibilityIdentifier("presets.\(field.rawValue)")
        text.widthAnchor.constraint(equalToConstant: 200).isActive = true
        mode.addItems(withTitles: [
            String(localized: "Replace", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            String(localized: "Append", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            String(localized: "Prefix", table: "LibraryUI", bundle: RedlampLocalization.bundle),
        ])
        mode.setAccessibilityIdentifier("presets.\(field.rawValue).mode")
    }
}

/// The preset the presets sheet shows, and the preset its rows make.
@MainActor
final class PresetEditor {
    private let name: NSTextField
    private let rows: [MetadataPreset.Field: PresetRow]
    private(set) var editing: MetadataPreset

    init(name: NSTextField, rows: [MetadataPreset.Field: PresetRow], editing: MetadataPreset) {
        self.name = name
        self.rows = rows
        self.editing = editing
    }

    func load(_ shown: MetadataPreset) {
        editing = shown
        name.stringValue = shown.name
        for (field, row) in rows {
            let entry = shown.fields[field]
            row.tick.state = entry == nil ? .off : .on
            row.text.stringValue = entry?.text ?? ""
            row.mode.selectItem(at: entry.flatMap { PresetRow.modes.firstIndex(of: $0.mode) } ?? 0)
        }
    }

    /// The fields ticked, each with its text and mode; nil without a name.
    func preset() -> MetadataPreset? {
        var saved = MetadataPreset(name: name.stringValue.trimmingCharacters(in: .whitespaces), fields: [:])
        saved.unknownFields = editing.unknownFields
        guard !saved.name.isEmpty else { return nil }
        for (field, row) in rows where row.tick.state == .on {
            var entry = editing.fields[field] ?? MetadataPreset.Entry("")
            entry.text = row.text.stringValue
            entry.mode = PresetRow.modes[max(row.mode.indexOfSelectedItem, 0)]
            saved.fields[field] = entry
        }
        return saved
    }
}

/// Radio buttons that turn each other off.
@MainActor
final class RadioGroup: NSObject {
    private let buttons: [NSButton]

    init(_ buttons: [NSButton]) {
        self.buttons = buttons
        super.init()
        for button in buttons {
            button.target = self
            button.action = #selector(chosen(_:))
        }
    }

    @objc private func chosen(_ sender: NSButton) {
        for button in buttons {
            button.state = button === sender ? .on : .off
        }
    }
}

/// A control's target that runs a closure.
@MainActor
final class ClosureTarget: NSObject {
    private let body: @MainActor () -> Void

    init(_ body: @escaping @MainActor () -> Void) {
        self.body = body
    }

    @objc func run() {
        body()
    }
}

/// Lightroom Classic's keyword-list file, imported and exported from the File menu and the Keyword List
/// panel's (LIB-21).
@MainActor
public enum KeywordFiles {
    /// Chooses the file in place of the Open and Save panels, for the regression suite.
    @_spi(Harness) public static var choosing: ((_ saving: Bool) -> URL?)?

    @discardableResult
    static func importKeywords(model: EditorModel) -> Bool {
        choose(saving: false, model: model) { url in
            Task { _ = await model.libraryPanels.importKeywords(from: url) }
        }
    }

    @discardableResult
    static func exportKeywords(model: EditorModel) -> Bool {
        choose(saving: true, model: model) { url in
            Task { _ = await model.libraryPanels.exportKeywords(to: url) }
        }
    }

    private static func choose(saving: Bool, model: EditorModel, then: @escaping @MainActor (URL) -> Void) -> Bool {
        guard model.library.service?.isReady == true else { return false }
        if let choosing {
            if let url = choosing(saving) {
                then(url)
            }
            return true
        }
        guard let window = EditorWindowController.frontWindow, !model.isModalDialogOpen else { return false }
        let panel: NSSavePanel
        if saving {
            panel = NSSavePanel()
            panel.nameFieldStringValue = "Keywords.txt"
        } else {
            let open = NSOpenPanel()
            open.canChooseDirectories = false
            open.allowsMultipleSelection = false
            panel = open
        }
        panel.allowedContentTypes = [.plainText]
        panel.message = saving ? String(
            localized: "Export the keyword list as Lightroom Classic's keyword-list file",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
            : String(
                localized: "Choose a keyword-list file, as Lightroom Classic exports them",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        model.isModalDialogOpen = true
        panel.beginSheetModal(for: window) { response in
            MainActor.assumeIsolated {
                model.isModalDialogOpen = false
                if response == .OK, let url = panel.url {
                    then(url)
                }
            }
        }
        return true
    }
}
