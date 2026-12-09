import AppKit
import RedlampDocument
import RedlampEngineAPI
import RedlampLibrary
import RedlampRecipes
import SwiftUI

/// Where the files go and what they're called.
struct ExportLocationSection: View {
    /// Where the settings put the exports, worked out when they change, not on every redraw: it
    /// reads files in the folder.
    let plan: ExportPlan
    /// The naming templates saved for renaming and importing, which exports share.
    let namingPresets: NamingPresetStore?
    @Binding var settings: ExportSettings
    @State private var chosenFolder: URL?

    private enum Choice: Hashable {
        case original, folder(URL), choose
    }

    var body: some View {
        Section(String(localized: "Location", table: "Export", bundle: RedlampLocalization.bundle)) {
            Picker(
                String(localized: "Export to", table: "Export", bundle: RedlampLocalization.bundle),
                selection: choice,
            ) {
                Text(String(localized: "Same Folder as Original", table: "Export", bundle: RedlampLocalization.bundle))
                    .tag(Choice.original)
                if let folder = settings.destinationFolder ?? chosenFolder {
                    Text(folder.lastPathComponent).tag(Choice.folder(folder))
                }
                Divider()
                Text(String(localized: "Choose…", table: "Export", bundle: RedlampLocalization.bundle))
                    .tag(Choice.choose)
            }
            .automationIdentifier("export.destination")
            LabeledContent(String(localized: "File name", table: "Export", bundle: RedlampLocalization.bundle)) {
                ExportNamingField(store: namingPresets, naming: $settings.naming, problem: plan.problem)
            }
            ForEach(template?.textNames ?? [], id: \.self) { name in
                TextField(Self.title(ofText: name), text: text(name), prompt: Text(Self.title(ofText: name)))
            }
            if template?.tokens.contains(where: { $0.field == .sequence }) == true {
                TextField(
                    String(localized: "Start numbers at", table: "Export", bundle: RedlampLocalization.bundle),
                    value: $settings.naming.sequenceStart,
                    format: .number,
                )
            }
            LabeledContent(String(localized: "Saves as", table: "Export", bundle: RedlampLocalization.bundle)) {
                Text(plan.savesAs)
                    .foregroundStyle(.secondary)
                    .truncationMode(.middle)
                    .lineLimit(1)
            }
            Picker(
                String(localized: "If the file exists", table: "Export", bundle: RedlampLocalization.bundle),
                selection: $settings.existingFiles,
            ) {
                ForEach(ExistingFilePolicy.allCases, id: \.self) {
                    Text(RedlampLocalization.exportTitle($0.name)).tag($0)
                }
            }
        }
        .onAppear { chosenFolder = settings.destinationFolder }
        .onChange(of: settings, initial: true) { plan.update(settings) }
    }

    /// The template as it's typed, for the texts and numbers it asks for.
    private var template: NamingTemplate? {
        try? NamingTemplate(parsing: settings.naming.template, asYouType: true)
    }

    /// `{text}` and `{text:shoot}`'s values.
    private func text(_ name: String) -> Binding<String> {
        Binding(
            get: { settings.naming.texts[name] ?? "" },
            set: { settings.naming.texts[name] = $0.isEmpty ? nil : $0 },
        )
    }

    /// Custom Text for `{text}`, Shoot Name for `{text:shoot}`, as Rename Photos calls them.
    static func title(ofText name: String) -> String {
        name.isEmpty
            ? String(localized: "Custom Text", table: "Export", bundle: RedlampLocalization.bundle)
            : String(localized: "\(name.capitalized) Name", table: "Export", bundle: RedlampLocalization.bundle)
    }

    private var choice: Binding<Choice> {
        Binding(
            get: { settings.destinationFolder.map(Choice.folder) ?? .original },
            set: { choice in
                switch choice {
                case .original:
                    settings.destinationFolder = nil
                case let .folder(url):
                    settings.destinationFolder = url
                case .choose:
                    // The picker sets its selection while its menu still tracks the mouse; the panel
                    // waits for the menu to close, as neither of these modes runs while a menu tracks.
                    RunLoop.main.perform(inModes: [.default, .modalPanel]) {
                        MainActor.assumeIsolated { chooseFolder() }
                    }
                }
            },
        )
    }

    private func chooseFolder() {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        panel.prompt = String(localized: "Choose", table: "Export", bundle: RedlampLocalization.bundle)
        panel.message = String(
            localized: "Choose the folder exports go to.",
            table: "Export",
            bundle: RedlampLocalization.bundle,
        )
        panel.directoryURL = settings.destinationFolder ?? plan.folder
        let chosen: @MainActor (NSApplication.ModalResponse) -> Void = { response in
            guard response == .OK, let url = panel.url else { return }
            chosenFolder = url
            settings.destinationFolder = url
        }
        // Not run modal: from a run loop block, a modal loop holds back the blocks queued with it
        // until it ends, and on macOS 27 the panel doesn't come up then.
        if let window = NSApp.modalWindow ?? NSApp.keyWindow {
            panel.beginSheetModal(for: window) { response in MainActor.assumeIsolated { chosen(response) } }
        } else {
            panel.begin { response in MainActor.assumeIsolated { chosen(response) } }
        }
    }
}

/// Format, quality or compression, bit depth and color space.
struct ExportFileSection: View {
    @Binding var settings: ExportSettings

    var body: some View {
        Section {
            Picker(
                String(localized: "Format", table: "Export", bundle: RedlampLocalization.bundle),
                selection: Binding(get: { settings.format }, set: { settings.setFormat($0) }),
            ) {
                Section(String(localized: "Lossy", table: "Export", bundle: RedlampLocalization.bundle)) {
                    ForEach(ExportFormat.lossy, id: \.self) { Text(RedlampLocalization.exportTitle($0.name)).tag($0) }
                }
                Section(String(localized: "Lossless", table: "Export", bundle: RedlampLocalization.bundle)) {
                    ForEach(ExportFormat.lossless, id: \.self) { Text(RedlampLocalization.exportTitle($0.name)).tag($0)
                    }
                }
            }
            .automationIdentifier("export.format")
            if settings.format.isLossless {
                if settings.format == .tiff {
                    Picker(
                        String(localized: "Compression", table: "Export", bundle: RedlampLocalization.bundle),
                        selection: $settings.tiffCompression,
                    ) {
                        ForEach(TIFFCompression.allCases, id: \.self) {
                            Text(RedlampLocalization.exportTitle($0.name)).tag($0)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            } else {
                LabeledContent(String(localized: "Quality", table: "Export", bundle: RedlampLocalization.bundle)) {
                    HStack(spacing: 8) {
                        Slider(
                            value: Binding(
                                get: { Double(settings.quality) },
                                set: { settings.quality = Int($0.rounded()) },
                            ),
                            in: 0 ... 100,
                        )
                        .controlSize(.small)
                        Text("\(settings.quality)")
                            .monospacedDigit()
                            .foregroundStyle(.secondary)
                            .frame(width: 32, alignment: .trailing)
                    }
                }
                .disabled(settings.limitsFileSize)
                LabeledContent {
                    HStack(spacing: 6) {
                        TextField(
                            String(localized: "Limit", table: "Export", bundle: RedlampLocalization.bundle),
                            value: $settings.fileSizeLimitKB,
                            format: .number.grouping(.never),
                        )
                        .labelsHidden()
                        .multilineTextAlignment(.trailing)
                        .frame(width: 64)
                        .disabled(!settings.limitsFileSize)
                        Text(String(localized: "KB", table: "Export", bundle: RedlampLocalization.bundle))
                            .foregroundStyle(.secondary)
                    }
                } label: {
                    Toggle(
                        String(localized: "Limit file size to", table: "Export", bundle: RedlampLocalization.bundle),
                        isOn: $settings.limitsFileSize,
                    )
                }
            }
            if settings.format.bitDepths.count > 1 {
                Picker(
                    String(localized: "Bit depth", table: "Export", bundle: RedlampLocalization.bundle),
                    selection: $settings.bitDepth,
                ) {
                    ForEach(settings.format.bitDepths, id: \.self) { Text(String(
                        localized: "\($0)-bit",
                        table: "Export",
                        bundle: RedlampLocalization.bundle,
                    )).tag($0) }
                }
                .pickerStyle(.segmented)
            }
            Picker(
                String(localized: "Color space", table: "Export", bundle: RedlampLocalization.bundle),
                selection: $settings.colorSpace,
            ) {
                ForEach(OutputColorSpace.allCases, id: \.self) { Text(RedlampLocalization.exportTitle($0.name)).tag($0)
                }
            }
        } header: {
            Text(String(localized: "File", table: "Export", bundle: RedlampLocalization.bundle))
        } footer: {
            Text(footer).formFooter()
        }
    }

    private var footer: String {
        switch settings.format {
        case .jpeg: String(
                localized: "Lossy and 8-bit: opens everywhere.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        case .heic: String(
                localized: "Lossy, about half the size of a JPEG of the same quality. 10-bit avoids banding in skies.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        case .avif: String(
                localized: "Lossy, smaller still than HEIC, and read by current browsers. 10-bit avoids banding in skies.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        case .jxl: String(
                localized: "Lossy, 8 or 16 bits, in smaller files than JPEG at the same quality. Read by macOS, Safari and Chrome.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        case .png: String(
                localized: "Lossless: every pixel kept exactly, in larger files.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        case .tiff: String(
                localized: "Lossless, for printing and further editing. LZW and ZIP shrink the file without losing anything.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        case .jxlLossless: String(
                localized: "Lossless: every pixel kept exactly, 8 or 16 bits, in smaller files than PNG. Read by macOS, Safari and Chrome.",
                table: "Export",
                bundle: RedlampLocalization.bundle,
            )
        }
    }
}

/// The border each photo is exported with (EDT-35).
struct ExportBorderSection: View {
    @Binding var border: ExportBorder
    let borders: [ExportBorder]

    var body: some View {
        Section {
            Picker(
                String(localized: "Border", table: "Export", bundle: RedlampLocalization.bundle),
                selection: $border,
            ) {
                Text(ExportBorder.asEdited.localizedTitle).tag(ExportBorder.asEdited)
                Text(ExportBorder.none.localizedTitle).tag(ExportBorder.none)
                if !borders.isEmpty {
                    Divider()
                    ForEach(borders, id: \.self) { Text($0.localizedTitle).tag($0) }
                }
                // A preset's recipe that's no longer in the library still draws its border.
                if case .recipe = border, !borders.contains(border) {
                    Text(border.localizedTitle).tag(border)
                }
            }
            .accessibilityIdentifier("export.border")
        } footer: {
            Text(String(localized: """
            As Edited keeps each photo's own border; None leaves it out, for a lab or a client; a \
            border from Recipes › Borders goes around every photo exported. Sizes include the border.
            """, table: "Export", bundle: RedlampLocalization.bundle))
                .formFooter()
        }
    }
}

/// The exported size, and its resolution for print.
struct ExportSizeSection: View {
    /// The photo's size, or its bordered canvas's when the export draws a border; nil while no photo is open.
    let photoSize: PixelSize?
    var bordered = false
    @Binding var sizing: ExportSizing
    @Binding var sharpening: OutputSharpening

    var body: some View {
        Section {
            Picker(
                String(localized: "Resize", table: "Export", bundle: RedlampLocalization.bundle),
                selection: $sizing.mode,
            ) {
                ForEach(ExportSizing.Mode.allCases, id: \.self) { mode in
                    Text(RedlampLocalization.exportTitle(mode.name)).tag(mode)
                    if mode == .full {
                        Divider()
                    }
                }
            }
            switch sizing.mode {
            case .full:
                EmptyView()
            case .longEdge:
                field(
                    String(localized: "Long edge", table: "Export", bundle: RedlampLocalization.bundle),
                    value: $sizing.longEdge,
                    unit: "px",
                )
            case .shortEdge:
                field(
                    String(localized: "Short edge", table: "Export", bundle: RedlampLocalization.bundle),
                    value: $sizing.shortEdge,
                    unit: "px",
                )
            case .dimensions:
                field(
                    String(localized: "Width", table: "Export", bundle: RedlampLocalization.bundle),
                    value: $sizing.width,
                    unit: "px",
                )
                field(
                    String(localized: "Height", table: "Export", bundle: RedlampLocalization.bundle),
                    value: $sizing.height,
                    unit: "px",
                )
            case .megapixels:
                LabeledContent(String(localized: "Megapixels", table: "Export", bundle: RedlampLocalization.bundle)) {
                    number(
                        TextField(
                            String(localized: "Megapixels", table: "Export", bundle: RedlampLocalization.bundle),
                            value: $sizing.megapixels,
                            format: .number.precision(.fractionLength(0 ... 1)),
                        ),
                        unit: "MP",
                    )
                }
            case .percentage:
                LabeledContent(String(localized: "Percentage", table: "Export", bundle: RedlampLocalization.bundle)) {
                    number(
                        TextField(
                            String(localized: "Percentage", table: "Export", bundle: RedlampLocalization.bundle),
                            value: $sizing.percentage,
                            format: .number.precision(.fractionLength(0)),
                        ),
                        unit: "%",
                    )
                }
            }
            if let photoSize {
                LabeledContent(String(
                    localized: "Exported size",
                    table: "Export",
                    bundle: RedlampLocalization.bundle,
                )) {
                    Text(readout(photoSize)).monospacedDigit().foregroundStyle(.secondary)
                }
            }
            if sizing.mode != .full {
                Picker(
                    String(localized: "Sharpening", table: "Export", bundle: RedlampLocalization.bundle),
                    selection: $sharpening,
                ) {
                    ForEach(OutputSharpening.allCases, id: \.self) {
                        Text(RedlampLocalization.exportTitle($0.name)).tag($0)
                    }
                }
                .pickerStyle(.segmented)
                .automationIdentifier("export.sharpening")
            }
            field(
                String(localized: "Resolution", table: "Export", bundle: RedlampLocalization.bundle),
                value: $sizing.ppi,
                unit: "ppi",
            )
        } header: {
            Text(String(localized: "Size", table: "Export", bundle: RedlampLocalization.bundle))
        } footer: {
            Text(String(localized: """
            Exports are developed at full resolution and reduced last, so sharpening and texture \
            look the same at every size. Sharpening adds crispness for the screen once a photo is \
            reduced; a photo exported at full size is left as it is. Exports are never enlarged. \
            Resolution only tells print layouts how large to place the photo.
            """, table: "Export", bundle: RedlampLocalization.bundle))
                .formFooter()
        }
    }

    private func readout(_ photoSize: PixelSize) -> String {
        let size = sizing.isValid ? sizing.resolve(photoSize) : photoSize
        let source = "\(photoSize.width) × \(photoSize.height)"
        let text = size == photoSize ? String(
            localized: "\(source) px (full size)",
            table: "Export",
            bundle: RedlampLocalization.bundle,
        ) : "\(source) → \(size.width) × \(size.height) px"
        return bordered ? String(
            localized: "\(text), border included",
            table: "Export",
            bundle: RedlampLocalization.bundle,
        ) : text
    }

    private func field(_ title: String, value: Binding<Int>, unit: String) -> some View {
        LabeledContent(title) {
            number(TextField(title, value: value, format: .number.grouping(.never)), unit: unit)
        }
    }

    private func number(_ field: TextField<Text>, unit: String) -> some View {
        HStack(spacing: 6) {
            field
                .labelsHidden()
                .multilineTextAlignment(.trailing)
                .frame(width: 72)
            Text(unit)
                .foregroundStyle(.secondary)
                .frame(width: 26, alignment: .leading)
        }
    }
}

private extension ExportBorder {
    var localizedTitle: String {
        switch self {
        case .asEdited:
            String(localized: "As Edited", table: "Export", bundle: RedlampLocalization.bundle)
        case .none:
            String(localized: "None", table: "Export", bundle: RedlampLocalization.bundle)
        case let .recipe(id, name, _):
            if let builtIn = BuiltInRecipes.recipe(id: id), builtIn.name == name {
                builtIn.localizedName
            } else {
                name
            }
        }
    }
}
