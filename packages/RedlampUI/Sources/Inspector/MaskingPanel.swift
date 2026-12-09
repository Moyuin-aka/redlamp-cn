import AppKit
import RedlampDesign
import RedlampEngineAPI
import SwiftUI

// The Masks panel's parts, shared by the SwiftUI panel (`MasksPanel`) and its AppKit port
// (`MasksPanelView`). The lists read `maskOutlines`, so dragging a mask's sliders doesn't
// re-render them.

/// The overlay's mode, and for the modes that tint, its color and opacity, as Lightroom's overlay
/// options.
struct MaskOverlayOptions: View {
    @Environment(EditorModel.self) private var model
    private static let opacitySpec = FieldSpec(range: 0 ... 100, unit: "%")

    var body: some View {
        @Bindable var model = model
        let tints = model.maskOverlayStyle.tints
        Grid(alignment: .leading, verticalSpacing: 8) {
            GridRow {
                Text(String(localized: "Mode", table: "Develop", bundle: RedlampLocalization.bundle))
                Picker(
                    String(localized: "Mode", table: "Develop", bundle: RedlampLocalization.bundle),
                    selection: $model.maskOverlayStyle,
                ) {
                    ForEach(MaskOverlayStyle.menu, id: \.self) { style in
                        Text(developText(style.name)).tag(style)
                    }
                }
                .labelsHidden()
                .automationIdentifier("masks.overlay.mode")
            }
            GridRow {
                Text(String(localized: "Color", table: "Develop", bundle: RedlampLocalization.bundle))
                Picker(
                    String(localized: "Color", table: "Develop", bundle: RedlampLocalization.bundle),
                    selection: $model.maskOverlayColor,
                ) {
                    ForEach(MaskOverlayColor.allCases, id: \.self) { color in
                        Text(developText(color.name)).tag(color)
                    }
                }
                .labelsHidden()
                .disabled(!tints)
                .automationIdentifier("masks.overlay.color")
            }
            GridRow {
                Text(String(localized: "Opacity", table: "Develop", bundle: RedlampLocalization.bundle))
                HStack {
                    Slider(value: $model.maskOverlayOpacity, in: 0 ... 1)
                    ValueFieldControl(
                        spec: Self.opacitySpec, value: (model.maskOverlayOpacity * 100).rounded(),
                        identifier: "masks.overlay.opacity", onChange: { model.maskOverlayOpacity = $0 / 100 },
                    )
                    .frame(width: ValueFieldControl.width(for: "100%"), height: Metrics.rowHeight)
                }
                .disabled(!tints)
            }
        }
        .font(Theme.labelFont)
        .controlSize(.small)
        .padding(12)
        .frame(width: 250)
    }
}

/// Drag to reorder: the row carries `payload`, and a row dropped on by another of its kind gives
/// it its place.
private struct Reorderable: ViewModifier {
    let payload: String
    let isEnabled: Bool
    let drop: (String) -> Bool
    @State private var isTargeted = false

    func body(content: Content) -> some View {
        if isEnabled {
            content
                .draggable(payload)
                .dropDestination(for: String.self) { items, _ in
                    items.first.map(drop) ?? false
                } isTargeted: { isTargeted = $0 }
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(
                    Color.accentColor,
                    lineWidth: isTargeted ? 1.5 : 0,
                ))
        } else {
            content
        }
    }

    /// The ID in a payload of `kind`, or nil for anything else dropped.
    static func id(in payload: String, kind: String) -> UUID? {
        guard payload.hasPrefix("redlamp.\(kind):") else { return nil }
        return UUID(uuidString: String(payload.dropFirst("redlamp.\(kind):".count)))
    }
}

/// The mask's Color swatch: a tint of a hue and saturation over what the mask covers, picked on a
/// wheel as Color Grading's are.
struct MaskColorSwatch: View {
    @Environment(EditorModel.self) private var model
    @State private var picking = false

    var body: some View {
        let hue = model.sliderValue(.localColorHue)
        let saturation = model.sliderValue(.localColorSaturation)
        HStack {
            Text(String(localized: "Color", table: "Develop", bundle: RedlampLocalization.bundle))
                .font(Theme.labelFont)
                .foregroundStyle(Theme.label)
            Spacer()
            Button {
                picking.toggle()
            } label: {
                ZStack {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(saturation > 0 ? Color
                            .wheelHue(hue, saturation: saturation / 100, brightness: 0.95) : .clear)
                    if saturation == 0 {
                        Path { path in
                            path.move(to: CGPoint(x: 2, y: 14))
                            path.addLine(to: CGPoint(x: 32, y: 2))
                        }
                        .stroke(Color.red.opacity(0.7), lineWidth: 1)
                    }
                    RoundedRectangle(cornerRadius: 3).strokeBorder(Theme.secondaryLabel, lineWidth: 1)
                }
                .frame(width: 34, height: 16)
            }
            .buttonStyle(.plain)
            .help(saturation > 0 ? String(
                localized: "Color: hue \(String(describing: Int(hue)))°, saturation \(String(describing: Int(saturation)))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) :
                String(
                    localized: "Color: none. Click to tint the mask",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            .popover(isPresented: $picking, arrowEdge: .leading) {
                VStack(spacing: 10) {
                    ColorWheel(
                        hue: .localColorHue, saturation: .localColorSaturation, label: String(
                            localized: "Color",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ),
                        stepName: "\(model.selectedMask?.name ?? "Mask") Color", diameter: 150,
                    )
                    ParameterSlider(parameter: .localColorHue)
                    ParameterSlider(parameter: .localColorSaturation)
                }
                .padding(12)
                .frame(width: 240)
                .environment(model)
            }
        }
    }
}

/// The selected mask's Curves: a point curve for every channel, or for red, green or blue, as
/// Lightroom's masks have.
struct MaskCurvesEditor: View {
    @Environment(EditorModel.self) private var model
    @State private var channel = CurveChannel.rgb

    var body: some View {
        let name = model.selectedMask?.name ?? "Mask"
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Text(String(localized: "Curve", table: "Develop", bundle: RedlampLocalization.bundle))
                    .font(Theme.labelFont)
                    .foregroundStyle(Theme.label)
                Spacer()
                ChoiceMenu(
                    String(localized: "Channel", table: "Develop", bundle: RedlampLocalization.bundle),
                    selection: $channel,
                )
                .controlSize(.mini)
                .fixedSize()
                Button {
                    model.resetMaskCurves()
                } label: {
                    Image(systemName: "arrow.counterclockwise")
                }
                .buttonStyle(.borderless)
                .disabled(model.selectedMask?.curves == nil)
                .help(String(
                    localized: "Reset the mask's Curves",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            }
            PointCurveGraph(
                points: model.maskCurve(channel), tint: channel.tint.color,
                begin: { model.beginEdit() },
                change: { model.setMaskCurve(channel, $0) },
                end: { model.endEdit(.mask(nil), "\(name) Curve") },
            )
            .frame(height: 210)
        }
    }
}

/// What acts on every mask: Update AI Masks (here, or on every selected photo) and Delete All.
struct MaskActionsMenu: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        Menu {
            Button(String(localized: "Update AI Masks", table: "Develop", bundle: RedlampLocalization.bundle)) {
                Task { await model.updateAIMasks() }
            }
            .disabled(model.aiMaskCount == 0 || model.aiMaskProgress != nil)
            if model.isMultiSelecting {
                Button(String(
                    localized: "Update AI Masks on \(String(describing: model.selectedCount)) Photos",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )) {
                    Task { await model.updateAIMasksInSelection() }
                }
                .disabled(model.aiMaskProgress != nil || model.settingsSync.progress != nil)
            }
            Divider()
            Button(
                String(localized: "Delete All Masks", table: "Develop", bundle: RedlampLocalization.bundle),
                role: .destructive,
            ) { model.deleteAllMasks() }
        } label: {
            Image(systemName: "ellipsis.circle")
        }
        .menuStyle(.button)
        .buttonStyle(.plain)
        .fixedSize()
        .help(String(
            localized: "Update AI Masks, Delete All Masks",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
        .automationIdentifier("masks.actions")
    }
}

struct NoMaskSelected: View {
    var body: some View {
        Text(String(
            localized: "Select a mask to edit its adjustments.",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
        .font(Theme.labelFont)
        .foregroundStyle(Theme.secondaryLabel)
        .padding(Theme.panelPadding)
    }
}

/// Mask presets: Lightroom-style adaptive ones, which compute their masks for the photo, and
/// the user's own. With several photos selected, a preset goes to each of them (UX-25).
struct MaskPresetsMenu: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        let presets = model.maskPresets
        let builtIn = Set(MaskPreset.builtIn.map(\.id))
        let photos = model.isMultiSelecting ? model.selectedCount : nil
        Menu {
            if let photos {
                Section(String(
                    localized: "Apply to \(String(describing: photos)) Selected Photos",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )) {
                    choices(presets)
                }
            } else {
                choices(presets)
            }
            let own = presets.filter { !builtIn.contains($0.id) }
            if !own.isEmpty {
                Divider()
                Menu(String(localized: "Delete Preset", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    ForEach(own) { preset in
                        Button(preset.localizedName, role: .destructive) { model.deleteMaskPreset(preset.id) }
                    }
                }
            }
        } label: {
            // Its symbol alone: with a label, New Mask beside it has no room at the inspector's width.
            Image(systemName: "wand.and.stars").font(Theme.labelFont)
        }
        .menuStyle(.button)
        .controlSize(.small)
        .fixedSize()
        .help(photos.map { String(
            localized: "Mask Presets, applied to the \(String(describing: $0)) selected photos",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ) } ?? String(localized: "Mask Presets", table: "Develop", bundle: RedlampLocalization.bundle))
        .accessibilityLabel(String(localized: "Mask Presets", table: "Develop", bundle: RedlampLocalization.bundle))
        .automationIdentifier("masks.presets")
    }

    private func choices(_ presets: [MaskPreset]) -> some View {
        ForEach(presets) { preset in
            Button(preset.localizedName) { Task { await model.applyMaskPreset(preset) } }
                .disabled(!model.canApply(preset) || model.aiMaskProgress != nil)
        }
    }
}

/// An AI mask's model to download, asked before anything downloads (App Review 4.2.3: the size
/// is shown, and nothing downloads without consent), or Sky's models, offered before it's made.
/// `onProceed` runs as the mask goes ahead: a download starts, or Not Now to an offer makes it.
struct ModelDownloadNotice: View {
    var onProceed: () -> Void = {}
    @Environment(EditorModel.self) private var model

    var body: some View {
        if let pending = model.pendingModel {
            NoticeCard(
                String(
                    localized: "\(developText(pending.kind.name)) masks use \(String(describing: pending.model.name)), a \(String(describing: pending.model.formattedSize)) download. It runs on this Mac; your photos are never uploaded. You can remove it in Settings › Models.",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
                    + (pending.model.licence.map { String(
                        localized: " Its licence: \($0).",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ) } ?? ""),
                tone: .info, symbol: "arrow.down.circle.fill",
            ) {
                HStack(spacing: 6) {
                    if let url = pending.model.licenceURL {
                        Link(
                            String(localized: "Read the licence", table: "Develop", bundle: RedlampLocalization.bundle),
                            destination: url,
                        ).font(Theme.labelFont)
                    }
                    Spacer()
                    Button(String(localized: "Not Now", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        model.declinePendingModel()
                    }
                    .automationIdentifier("masks.download.notNow")
                    Button(String(localized: "Download", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        onProceed()
                        Task { await model.downloadPendingModel() }
                    }
                    .keyboardShortcut(.defaultAction)
                    .automationIdentifier("masks.download")
                }
                .controlSize(.small)
            }
        } else if let offer = model.offeredModels {
            NoticeCard(Self.skyOffer(offer.models), tone: .info, symbol: "arrow.down.circle.fill") {
                HStack(spacing: 6) {
                    if let url = offer.models.lazy.compactMap(\.licenceURL).first {
                        Link(
                            String(localized: "Read the licence", table: "Develop", bundle: RedlampLocalization.bundle),
                            destination: url,
                        ).font(Theme.labelFont)
                    }
                    Spacer()
                    Button(String(localized: "Not Now", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        onProceed()
                        Task { await model.declineOfferedModels() }
                    }
                    .automationIdentifier("masks.download.notNow")
                    Button(String(localized: "Download", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        onProceed()
                        Task { await model.downloadOfferedModels() }
                    }
                    .keyboardShortcut(.defaultAction)
                    .automationIdentifier("masks.download")
                }
                .controlSize(.small)
            }
        }
    }

    /// The offer of Sky's models: their names and size together, what they find, where they run.
    static func skyOffer(_ models: [ModelInfo]) -> String {
        let one = models.count == 1
        let size = ByteCountFormatter.string(
            fromByteCount: Int64(models.map(\.downloadBytes).reduce(0, +)), countStyle: .file,
        )
        let licences = Set(models.compactMap(\.licence)).sorted()
        let message = one
            ? String(
                localized: "Sky masks are better with \(ListFormatter.localizedString(byJoining: models.map(\.name))), a \(size) download: it finds the sky that branches, wires and buildings cut off. Without it, Sky is estimated from the photo's colours. It runs on this Mac; your photos are never uploaded. You can remove it in Settings › Models.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "Sky masks are better with \(ListFormatter.localizedString(byJoining: models.map(\.name))), together a \(size) download: they find the sky that branches, wires and buildings cut off. Without them, Sky is estimated from the photo's colours. They run on this Mac; your photos are never uploaded. You can remove them in Settings › Models.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        guard !licences.isEmpty else { return message }
        return message + String(
            localized: " Licences: \(ListFormatter.localizedString(byJoining: licences)).",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        )
    }
}

struct DrawingHint: View {
    @Environment(EditorModel.self) private var model

    private var hint: String {
        if model.isRefiningEdges {
            return String(
                localized: "Paint over an edge to solve it again from the photo, hair by hair. [ and ] or ⌘-scroll change the size.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        return switch model.drawingKind {
        case .radial: String(
                localized: "Drag on the photo to draw the radial gradient. Shift keeps it circular.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .brush: String(
                localized: "Paint on the photo. Hold Option to erase; [ and ] or ⌘-scroll change the size, with Shift the feather. Hold Space to move the photo.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .colorRange: String(
                localized: "Click or drag on the photo to sample a color. Shift-click adds a sample (up to 5).",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .luminanceRange: String(
                localized: "Click on the photo to select tones like the one there.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .objects: model.objectSelection == .rectangle
            ? String(
                localized: "Click an object, or drag a box around it, to select it. Click again to add to it, Option-click to take away.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "Click an object, or brush over it, to select it. Click or brush again to add to it, with Option to take away.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        default: String(
                localized: "Drag on the photo from full effect to no effect.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    /// Tools that stay armed until Done: each stroke or sample adds to the same component.
    private var staysArmed: Bool {
        [.brush, .colorRange, .luminanceRange, .objects].contains(model.drawingKind)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 8) {
                Image(systemName: model.isRefiningEdges ? "wand.and.rays" : model.drawingKind?.symbol ?? "hand.draw")
                Text(hint)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button(model.isRefiningEdges || staysArmed && model.drawingComponentID != nil ? String(
                    localized: "Done",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ) : String(localized: "Cancel", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.cancelDrawing()
                }
                .controlSize(.mini)
                .automationIdentifier("masks.hint.done")
            }
            if model.isRefiningEdges {
                EdgeBrushSize()
            }
            if model.drawingKind == .objects {
                @Bindable var model = model
                ControlRow(label: String(localized: "Drag", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    ChoiceMenu(
                        String(localized: "Drag", table: "Develop", bundle: RedlampLocalization.bundle),
                        selection: $model.objectSelection,
                    )
                    .controlSize(.small)
                    .help(String(
                        localized: "What a drag on the photo selects with: a box around the object, or a stroke over it",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                }
            }
        }
        .font(Theme.captionFont)
        .foregroundStyle(Theme.label)
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(Theme.selection))
        .padding(.horizontal, Theme.panelPadding)
        .padding(.bottom, 10)
    }
}

/// The Refine Edge brush's size, and whether a stroke is being solved.
struct EdgeBrushSize: View {
    @Environment(EditorModel.self) private var model
    private static let sizeSpec = FieldSpec(range: 1 ... 100)

    var body: some View {
        @Bindable var model = model
        HStack(spacing: 8) {
            Text(String(localized: "Size", table: "Develop", bundle: RedlampLocalization.bundle))
            Slider(value: $model.edgeBrushSize, in: Self.sizeSpec.range)
                .controlSize(.mini)
            ValueFieldControl(
                spec: Self.sizeSpec, value: model.edgeBrushSize.rounded(), identifier: "masks.edgeBrush.size",
                onChange: { model.edgeBrushSize = $0 },
            )
            .frame(width: ValueFieldControl.width(for: "100"), height: Metrics.rowHeight)
            ProgressView()
                .controlSize(.mini)
                .opacity(model.isSolvingEdges ? 1 : 0)
        }
    }
}

/// The photo's masks, newest first: each row with its coverage, its name, its eye, and on the
/// selected row and the one under the pointer a menu of the context menu's actions. The canvas
/// previews the mask under the pointer.
struct MaskList: View {
    @Environment(EditorModel.self) private var model
    @State private var hovered: UUID?
    @State private var renaming: UUID?
    @State private var draftName = ""
    /// The mask Save as Mask Preset… names a preset after, while it asks.
    @State private var presetSource: UUID?
    @State private var presetName = ""

    var body: some View {
        VStack(spacing: 2) {
            ForEach(model.maskOutlines.reversed()) { mask in
                let selected = mask.id == model.selectedMaskID
                HStack(spacing: 8) {
                    MaskThumbnail(image: model.maskThumbnails[mask.id], symbol: mask.components.first?.kind?.symbol)
                    if renaming == mask.id {
                        TextField(
                            String(localized: "Name", table: "Develop", bundle: RedlampLocalization.bundle),
                            text: $draftName,
                        )
                        .textFieldStyle(.plain)
                        .font(Theme.labelFont)
                        .onSubmit {
                            model.renameMask(mask.id, to: draftName)
                            renaming = nil
                        }
                        .automationIdentifier("masks.row.\(mask.id.uuidString).name")
                    } else {
                        Text(mask.name)
                            .font(Theme.labelFont)
                            .foregroundStyle(mask.isVisible ? Theme.value : Theme.tertiaryLabel)
                    }
                    Spacer()
                    Button {
                        // The click's own flags, or the keyboard's when it arrives without them.
                        let option = NSApp.currentEvent?.modifierFlags.contains(.option) == true
                            || NSEvent.modifierFlags.contains(.option)
                        if option {
                            model.showMaskAlone(mask.id)
                        } else {
                            model.toggleMaskVisibility(mask.id)
                        }
                    } label: {
                        Image(systemName: mask.isVisible ? "eye" : "eye.slash")
                            .font(.system(size: 11))
                            .foregroundStyle(Theme.secondaryLabel)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(mask.isVisible ? String(
                        localized: "Hide \(String(describing: mask.name))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ) : String(
                        localized: "Show \(String(describing: mask.name))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .automationIdentifier("masks.row.\(mask.id.uuidString).eye")
                    .help(mask
                        .isVisible ? String(
                            localized: "Hide mask. Option-click to show it alone",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ) :
                        String(
                            localized: "Show mask. Option-click to show it alone",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ))
                    if selected || hovered == mask.id {
                        Menu {
                            actions(for: mask)
                        } label: {
                            Image(systemName: "ellipsis.circle").font(.system(size: 11))
                        }
                        .menuStyle(.button)
                        .buttonStyle(.plain)
                        .menuIndicator(.hidden)
                        .fixedSize()
                        .foregroundStyle(Theme.secondaryLabel)
                        .help(String(
                            localized: "Rename, Duplicate, Save as Mask Preset, Delete",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ))
                        .accessibilityLabel(String(
                            localized: "\(String(describing: mask.name))'s actions",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ))
                        .automationIdentifier("masks.row.\(mask.id.uuidString).menu")
                    }
                }
                .padding(.horizontal, 8)
                .frame(height: 28)
                .background(RoundedRectangle(cornerRadius: 6).fill(selected ? Theme.selection : .clear))
                .contentShape(Rectangle())
                .accessibilityElement(children: .contain)
                .accessibilityLabel(mask.name)
                .accessibilityAddTraits(selected ? .isSelected : [])
                .automationIdentifier("masks.row.\(mask.id.uuidString)")
                .onHover { inside in
                    if inside {
                        hovered = mask.id
                    } else if hovered == mask.id {
                        hovered = nil
                    }
                    model.hoveredMaskID = hovered
                }
                // A row taken away under the pointer, as deleting its mask does, gets no hover's
                // end from SwiftUI.
                .onDisappear {
                    if hovered == mask.id {
                        hovered = nil
                    }
                    if model.hoveredMaskID == mask.id {
                        model.hoveredMaskID = nil
                    }
                }
                .onTapGesture(count: 2) {
                    draftName = mask.name
                    renaming = mask.id
                }
                .onTapGesture { model.selectMask(mask.id) }
                .modifier(Reorderable(payload: "redlamp.mask:\(mask.id.uuidString)", isEnabled: renaming != mask.id) {
                    guard let dragged = Reorderable.id(in: $0, kind: "mask") else { return false }
                    model.moveMask(dragged, onto: mask.id)
                    return true
                })
                .contextMenu {
                    actions(for: mask)
                }
            }
        }
        .onDisappear { model.hoveredMaskID = nil }
        // The list outlives photos and selections, so an unfinished rename mustn't.
        .onChange(of: model.selectedMaskID) { cancelRename() }
        .onChange(of: model.selection) { cancelRename() }
        .alert(
            String(localized: "Save Mask Preset", table: "Develop", bundle: RedlampLocalization.bundle),
            isPresented: Binding(
                get: { presetSource != nil }, set: {
                    if !$0 {
                        presetSource = nil
                    }
                },
            ),
        ) {
            TextField(
                String(localized: "Name", table: "Develop", bundle: RedlampLocalization.bundle),
                text: $presetName,
            )
            Button(String(localized: "Save", table: "Develop", bundle: RedlampLocalization.bundle)) {
                if let source = presetSource {
                    model.saveMaskPreset(from: source, name: presetName)
                }
                presetSource = nil
            }
            Button(String(localized: "Cancel", table: "Develop", bundle: RedlampLocalization.bundle), role: .cancel) {
                presetSource = nil
            }
        } message: {
            Text(String(
                localized: "A preset with the same name is replaced.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }

    private func cancelRename() {
        renaming = nil
        draftName = ""
    }

    @ViewBuilder
    private func actions(for mask: MaskOutline) -> some View {
        Button(String(localized: "Rename…", table: "Develop", bundle: RedlampLocalization.bundle)) {
            draftName = mask.name
            renaming = mask.id
        }
        Toggle(
            String(localized: "Invert", table: "Develop", bundle: RedlampLocalization.bundle),
            isOn: Binding(get: { mask.inverted }, set: { model.setMaskInverted(mask.id, $0) }),
        )
        Button(String(localized: "Duplicate", table: "Develop", bundle: RedlampLocalization.bundle)) {
            model.duplicateMask(mask.id)
        }
        Button(String(localized: "Duplicate and Invert", table: "Develop", bundle: RedlampLocalization.bundle)) {
            model.duplicateMask(
                mask.id,
                inverted: true,
            )
        }
        Button(String(localized: "Reset Adjustments", table: "Develop", bundle: RedlampLocalization.bundle)) {
            model.resetMaskAdjustments(mask.id)
        }
        Button(String(localized: "Save as Mask Preset…", table: "Develop", bundle: RedlampLocalization.bundle)) {
            presetName = mask.name
            presetSource = mask.id
        }
        Divider()
        Button(
            String(
                localized: "Delete \(String(describing: mask.name))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ),
            role: .destructive,
        ) { model.deleteMask(mask.id) }
    }
}

/// The selected mask's settings: its name with Invert and Reset, Amount, its components, the
/// selected component's own settings, then its effect and adjustments.
struct SelectedMaskEditor: View {
    let mask: MaskOutline
    @Environment(EditorModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            SubsectionHeader(title: mask.name, parameters: [], localizesTitle: false) {
                MaskHeaderControls(mask: mask)
            }
            ParameterSlider(parameter: .maskAmount)
            Spacer().frame(height: 6)
            SubsectionHeader(
                title: String(
                    localized: "Components, applied top to bottom",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ),
                parameters: [],
            )
            ForEach(mask.components) { component in
                ComponentRow(mask: mask, component: component)
            }
            ComponentOperationButtons(mask: mask)
                .padding(.top, 4)

            switch MasksPanel.componentTools(model) {
            case .radial:
                ParameterSlider(parameter: .maskFeather)
                    .padding(.top, 6)
            case .brush:
                BrushChoicePicker()
                    .padding(.top, 6)
                ForEach(ParameterID.brushParameters, id: \.self) { parameter in
                    ParameterSlider(parameter: parameter)
                }
                AutoMaskToggle()
            case .colorRange:
                ParameterSlider(parameter: .maskColorRefine)
                    .padding(.top, 6)
                ColorSampleList()
            case .luminanceRange:
                LuminanceRangeEditor()
                    .padding(.top, 6)
            case .depthRange:
                DepthRangeEditor()
                    .padding(.top, 6)
            case let kind? where kind.isAI:
                ParameterSlider(parameter: .maskAIFeather)
                    .padding(.top, 6)
                ParameterSlider(parameter: .maskAIEdge)
                AIComponentTools(mask: mask)
            default:
                EmptyView()
            }

            Spacer().frame(height: 6)
            ParameterSlider(parameter: .maskDetail)
            Spacer().frame(height: 4)
            MaskEffectMenu(mask: mask)
            ForEach(ParameterID.localParameters.filter { !ParameterID.swatchParameters.contains($0) }, id: \.self) {
                parameter in
                ParameterSlider(parameter: parameter)
                if MasksPanel.gapAfter.contains(parameter) {
                    Spacer().frame(height: 4)
                }
            }
            MaskColorSwatch()
            MaskCurvesEditor()
                .padding(.top, 6)
            MaskPointColor(mask: mask)
        }
        .padding(.horizontal, Theme.panelPadding)
        .padding(.bottom, 14)
    }
}

extension MasksPanel {
    /// Local adjustments come in groups, like the Basic panel's.
    static let gapAfter: Set<ParameterID> = [.localTint, .localBlacks, .localDehaze, .localDefringe]

    /// Which component settings to show: the brush while brushing, otherwise the selected
    /// component's own.
    @MainActor static func componentTools(_ model: EditorModel) -> MaskKind? {
        if model.isBrushing {
            return .brush
        }
        let kind = model.selectedComponentOutline?.kind
        if let kind, kind.isAI {
            return kind
        }
        return [.radial, .brush, .colorRange, .luminanceRange].contains(kind) ? kind : nil
    }
}

/// Lightroom's A, B and Erase brushes.
struct BrushChoicePicker: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        @Bindable var model = model
        ControlRow(label: String(localized: "Brush", table: "Develop", bundle: RedlampLocalization.bundle)) {
            ChoiceMenu(
                String(localized: "Brush", table: "Develop", bundle: RedlampLocalization.bundle),
                selection: $model.activeBrush,
            )
            .controlSize(.small)
            .help(String(
                localized: "A, B and Erase each keep their own size, feather, flow and density; Erase takes paint away",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }
}

struct AutoMaskToggle: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        Toggle(String(localized: "Auto Mask", table: "Develop", bundle: RedlampLocalization.bundle), isOn: Binding(
            get: { model.brushes[model.activeBrush].autoMask },
            set: { model.brushes[model.activeBrush].autoMask = $0 },
        ))
        .toggleStyle(.checkbox)
        .controlSize(.small)
        .font(Theme.labelFont)
        // A small checkbox is 14.12 pt tall; a whole height puts it, and the rows under it, on
        // the same pixels in the AppKit panel, which hosts it on its own.
        .frame(height: 14)
        .help(String(
            localized: "Keeps the brush to colors like the one under its center",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
        .automationIdentifier("masks.brush.autoMask")
    }
}

/// The selected Color Range's samples, removable while more than one is left.
struct ColorSampleList: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        let samples = model.selectedColorRange?.samples ?? []
        HStack(spacing: 6) {
            Text(String(
                localized: "\(String(describing: samples.count)) of \(String(describing: ColorRangeMask.maximumSamples)) samples",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            .font(Theme.captionFont)
            .foregroundStyle(Theme.secondaryLabel)
            Spacer()
            if samples.count > 1 {
                Button(String(localized: "Remove Last", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.removeColorSample(at: samples.count - 1)
                }
                .controlSize(.mini)
                .automationIdentifier("masks.colorRange.removeLast")
            }
        }
    }
}

/// Luminance Range: a lightness bar with four handles, and the luminance map.
struct LuminanceRangeEditor: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            LuminanceRangeBar()
            LuminanceMapToggle()
        }
    }
}

struct LuminanceRangeBar: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        RangeBar(
            title: String(localized: "Luminance Range", table: "Develop", bundle: RedlampLocalization.bundle), colors: [
                .black,
                .white,
            ],
            range: model.selectedLuminanceRange ?? LuminanceRangeMask(),
            onChange: { model.setLuminanceRange($0) }, historyName: "Luminance Range", kind: .luminanceRange,
        )
    }
}

/// Show Luminance Map, under the range's bar. The AppKit panel hosts it on its own, as it
/// does Auto Mask, so it lands on the same pixels.
struct LuminanceMapToggle: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Toggle(
            String(localized: "Show Luminance Map", table: "Develop", bundle: RedlampLocalization.bundle),
            isOn: $model.showLuminanceMap,
        )
        .toggleStyle(.checkbox)
        .controlSize(.small)
        .font(Theme.labelFont)
        .frame(height: 14)
        .automationIdentifier("masks.luminanceMap")
    }
}

/// Depth Range: the same bar over depth, far on the left.
struct DepthRangeEditor: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        RangeBar(
            title: String(localized: "Depth Range", table: "Develop", bundle: RedlampLocalization.bundle), colors: [
                Color(white: 0.15),
                Color(white: 0.95),
            ],
            range: model.selectedDepthRange ?? LuminanceRangeMask(),
            onChange: { model.setDepthRange($0) }, historyName: "Depth Range", kind: .depthRange,
            ends: (
                String(localized: "Far", table: "Develop", bundle: RedlampLocalization.bundle),
                String(localized: "Near", table: "Develop", bundle: RedlampLocalization.bundle),
            ),
        )
    }
}

/// A 0...100 bar with four handles: where the range starts, is full, stops being full, ends.
struct RangeBar: View {
    let title: String
    let colors: [Color]
    let range: LuminanceRangeMask
    let onChange: (LuminanceRangeMask) -> Void
    let historyName: String
    let kind: MaskKind
    var ends: (String, String)?
    @Environment(EditorModel.self) private var model
    @State private var dragging: Int?

    private static let stopSpec = FieldSpec(range: 0 ... 100)
    private static let stopNames = [
        String(localized: "Where the range starts", table: "Develop", bundle: RedlampLocalization.bundle),
        String(localized: "Where it's full from", table: "Develop", bundle: RedlampLocalization.bundle),
        String(localized: "Where it stops being full", table: "Develop", bundle: RedlampLocalization.bundle),
        String(localized: "Where it ends", table: "Develop", bundle: RedlampLocalization.bundle),
    ]

    var body: some View {
        let stops = Self.stops(of: range)
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(Theme.labelFont)
                .foregroundStyle(Theme.label)
            GeometryReader { geometry in
                let width = geometry.size.width
                ZStack(alignment: .topLeading) {
                    LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing)
                        .frame(height: 10)
                        .clipShape(RoundedRectangle(cornerRadius: 3))
                        .offset(y: 4)
                    Path { path in
                        let xs = stops.map { $0 / 100 * width }
                        path.move(to: CGPoint(x: xs[0], y: 22))
                        path.addLine(to: CGPoint(x: xs[1], y: 16))
                        path.addLine(to: CGPoint(x: xs[2], y: 16))
                        path.addLine(to: CGPoint(x: xs[3], y: 22))
                    }
                    .stroke(Color.accentColor, lineWidth: 1.5)
                    ForEach(0 ..< 4, id: \.self) { index in
                        let inner = index == 1 || index == 2
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(inner ? Color.white : Color.white.opacity(0.6))
                            .overlay(RoundedRectangle(cornerRadius: 1.5).strokeBorder(Color.black.opacity(0.6)))
                            .frame(width: inner ? 7 : 5, height: 18)
                            .position(x: stops[index] / 100 * width, y: 9)
                            .gesture(handleDrag(index, width: width))
                    }
                }
            }
            .frame(height: 24)
            HStack(spacing: 0) {
                ForEach(0 ..< 4, id: \.self) { index in
                    if index > 0 {
                        Spacer(minLength: 4)
                    }
                    stopField(index, value: stops[index])
                }
            }
            if let ends {
                HStack {
                    Text(ends.0)
                    Spacer()
                    Text(ends.1)
                }
                .font(Theme.captionFont)
                .foregroundStyle(Theme.secondaryLabel)
            }
        }
    }

    /// Where the range starts, is full from, stops being full, and ends.
    static func stops(of range: LuminanceRangeMask) -> [Double] {
        [range.lower - range.lowerFeather, range.lower, range.upper, range.upper + range.upperFeather]
    }

    /// The range with stop `index` moved to `value`, the other stops where they were.
    static func moving(_ index: Int, to value: Double, in range: LuminanceRangeMask) -> LuminanceRangeMask {
        var range = range
        let value = min(max(value, 0), 100)
        switch index {
        case 0: range.lowerFeather = max(range.lower - value, 0)
        case 1:
            let start = range.lower - range.lowerFeather
            range.lower = min(max(value, start), range.upper)
            range.lowerFeather = range.lower - start
        case 2:
            let end = range.upper + range.upperFeather
            range.upper = max(min(value, end), range.lower)
            range.upperFeather = end - range.upper
        default: range.upperFeather = max(value - range.upper, 0)
        }
        return range
    }

    /// A stop's value, scrubbed or typed.
    private func stopField(_ index: Int, value: Double) -> some View {
        ValueFieldControl(
            spec: Self.stopSpec, value: value.rounded(), identifier: "masks.\(kind.rawValue).stop\(index + 1)",
            onBegin: { model.beginEdit() },
            onChange: { onChange(Self.moving(index, to: $0, in: range)) },
            onEnd: { model.endEdit(.mask(kind), historyName) },
            onCommit: { typed in
                model.beginEdit()
                onChange(Self.moving(index, to: typed, in: range))
                model.endEdit(.mask(kind), historyName)
            },
        )
        .frame(width: ValueFieldControl.width(for: "100"), height: Metrics.rowHeight)
        .help(Self.stopNames[index])
    }

    private func handleDrag(_ index: Int, width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { gesture in
                if dragging == nil {
                    dragging = index
                    model.beginEdit()
                }
                onChange(Self.moving(index, to: gesture.location.x / max(width, 1) * 100, in: range))
            }
            .onEnded { _ in
                dragging = nil
                model.endEdit(.mask(kind), historyName)
            }
    }
}

/// The mask's effect, above its sliders, as Lightroom's Effect menu: Redlamp's effects and the
/// user's each set the mask's sliders and Curves, and the menu shows which one it has (UX-27).
/// Save Current Settings as Effect… keeps the mask's own, and Delete Effect takes them away.
struct MaskEffectMenu: View {
    let mask: MaskOutline
    @Environment(EditorModel.self) private var model
    /// Save Current Settings as Effect… is asking for a name.
    @State private var naming = false
    @State private var name = ""

    var body: some View {
        let own = model.userMaskEffects
        let current = model.maskEffect(of: mask.id)
        ControlRow(label: String(localized: "Effect", table: "Develop", bundle: RedlampLocalization.bundle)) {
            Menu {
                choices(MaskEffect.builtIn, current: current)
                if !own.isEmpty {
                    Divider()
                    choices(own, current: current)
                }
                Divider()
                Button(String(
                    localized: "Save Current Settings as Effect…",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )) {
                    name = model.recipe.mask(mask.id)?.name ?? mask.name
                    naming = true
                }
                .disabled(model.recipe.mask(mask.id)?.isAdjusted != true)
                if !own.isEmpty {
                    Menu(String(localized: "Delete Effect", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        ForEach(own) { effect in
                            Button(effect.localizedName, role: .destructive) { model.deleteMaskEffect(effect.id) }
                        }
                    }
                }
            } label: {
                Text(model.effectTitle(of: mask.id)).font(Theme.labelFont)
            }
            .menuStyle(.button)
            .controlSize(.small)
            .help(String(
                localized: "Set the mask's sliders and Curves from an effect, or keep them as one",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            .automationIdentifier("masks.mask.effect")
        }
        .alert(
            String(localized: "Save Effect", table: "Develop", bundle: RedlampLocalization.bundle),
            isPresented: $naming,
        ) {
            TextField(String(localized: "Name", table: "Develop", bundle: RedlampLocalization.bundle), text: $name)
            Button(String(localized: "Save", table: "Develop", bundle: RedlampLocalization.bundle)) {
                model.saveMaskEffect(
                    from: mask.id,
                    name: name,
                )
            }
            .keyboardShortcut(.defaultAction)
            Button(String(localized: "Cancel", table: "Develop", bundle: RedlampLocalization.bundle), role: .cancel) {}
        } message: {
            Text(String(
                localized: "An effect with the same name is replaced.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }

    private func choices(_ effects: [MaskEffect], current: MaskEffect?) -> some View {
        ForEach(effects) { effect in
            Button {
                model.applyMaskEffect(effect, to: mask.id)
            } label: {
                if effect.id == current?.id {
                    Label(effect.localizedName, systemImage: "checkmark")
                } else {
                    Text(effect.localizedName)
                }
            }
        }
    }
}

struct ResetMaskButton: View {
    let mask: MaskOutline
    @Environment(EditorModel.self) private var model

    var body: some View {
        Button(String(localized: "Reset", table: "Develop", bundle: RedlampLocalization.bundle)) {
            model.resetMaskAdjustments(mask.id)
        }
        .controlSize(.mini)
        .automationIdentifier("masks.mask.reset")
    }
}

/// Invert for the whole mask, and Reset, beside its name at the top of its settings. The AppKit
/// panel keeps a mask's settings through an Invert, so this reads the mask's state from the model.
struct MaskHeaderControls: View {
    let mask: MaskOutline
    @Environment(EditorModel.self) private var model

    var body: some View {
        let inverted = model.maskOutlines.first { $0.id == mask.id }?.inverted ?? mask.inverted
        Toggle(
            String(localized: "Invert", table: "Develop", bundle: RedlampLocalization.bundle),
            isOn: Binding(get: { inverted }, set: { model.setMaskInverted(mask.id, $0) }),
        )
        .toggleStyle(.checkbox)
        .controlSize(.mini)
        .font(Theme.captionFont)
        .help(String(localized: "Invert the whole mask", table: "Develop", bundle: RedlampLocalization.bundle))
        .automationIdentifier("masks.mask.invert")
        ResetMaskButton(mask: mask)
    }
}

/// Refine Edges and the Refine Edge Brush, under an AI component's Feather and Edge, for the
/// component selected when they're clicked.
struct AIComponentTools: View {
    let mask: MaskOutline
    @Environment(EditorModel.self) private var model

    var body: some View {
        if let component = model.selectedComponentOutline {
            HStack(spacing: 6) {
                Button(String(localized: "Refine Edges", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    Task { await model.refineEdges(
                        component.id,
                        in: mask.id,
                    ) }
                }
                .help(String(
                    localized: "Solve the mask's edge again from the photo",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
                .automationIdentifier("masks.refineEdges")
                Button(String(localized: "Refine Edge Brush", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.startRefiningEdges(
                        component.id,
                        in: mask.id,
                    )
                }
                .help(String(
                    localized: "Paint over an edge to solve it again, hair by hair",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
                .automationIdentifier("masks.refineEdgeBrush")
            }
            .controlSize(.small)
            .font(Theme.labelFont)
            .frame(height: Metrics.rowHeight)
            .padding(.top, 2)
        }
    }
}

/// A component of the selected mask: the operation's icon as a menu, its kind and name, its
/// Invert, and a menu button for Delete and an AI component's refinements.
struct ComponentRow: View {
    let mask: MaskOutline
    let component: MaskOutline.Component
    @Environment(EditorModel.self) private var model

    /// "Subject 1"; a People component names its part and person, "Face Skin · Person 2", and a
    /// Landscape component its class, "Water".
    private func title(_ index: Int) -> String {
        if component.kind == .landscape, let landscape = component.part.flatMap(LandscapeClass.init(rawValue:)) {
            return developText(landscape.name)
        }
        guard component.kind == .people else {
            return String(
                localized: "\(developText(component.kind?.name ?? "Newer Component")) \(String(describing: index))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        let part = component.part.flatMap(PersonPart.init(rawValue:)) ?? .entirePerson
        guard let person = model.personNumber(part: part, instance: component.instance)
        else { return developText(part.name) }
        return String(
            localized: "\(developText(part.name)) · Person \(String(person))",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        )
    }

    var body: some View {
        let selected = component.id == model.selectedComponentOutline?.id
        let index = (mask.components.firstIndex(of: component) ?? 0) + 1
        HStack(spacing: 8) {
            Menu {
                operations
            } label: {
                Image(systemName: component.operation.symbol)
                    .font(.system(size: 9, weight: .bold))
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .fixedSize()
            .frame(width: 14)
            .foregroundStyle(Theme.secondaryLabel)
            .help(String(
                localized: "\(developText(component.operation.name)): choose how it combines",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            .accessibilityLabel(developText(component.operation.name))
            .automationIdentifier("masks.component.\(component.id.uuidString).operation")
            Image(systemName: component.kind?.symbol ?? "questionmark.square.dashed")
                .font(.system(size: 11))
            Text(title(index))
                .font(Theme.labelFont)
            Spacer()
            if component.kind == .brush || component.kind == .colorRange || component.kind == .luminanceRange {
                Button {
                    if component.kind == .brush {
                        model.editBrush(component.id, in: mask.id)
                    } else {
                        model.resampleRange(component.id, in: mask.id)
                    }
                } label: {
                    Image(systemName: component.kind == .brush ? "paintbrush.pointed" : "eyedropper")
                        .font(.system(size: 10))
                }
                .buttonStyle(.plain)
                .foregroundStyle(Theme.secondaryLabel)
                .help(component.kind == .brush ? String(
                    localized: "Paint into this brush",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ) : String(localized: "Sample again", table: "Develop", bundle: RedlampLocalization.bundle))
                .automationIdentifier("masks.component.\(component.id.uuidString).edit")
            }
            Toggle(String(localized: "Invert", table: "Develop", bundle: RedlampLocalization.bundle), isOn: Binding(
                get: { component.inverted },
                set: { model.setComponentInverted(component.id, in: mask.id, $0) },
            ))
            .toggleStyle(.checkbox)
            .controlSize(.mini)
            .font(Theme.captionFont)
            .automationIdentifier("masks.component.\(component.id.uuidString).invert")
            Menu {
                refinements
                Button(
                    String(localized: "Delete", table: "Develop", bundle: RedlampLocalization.bundle),
                    role: .destructive,
                ) { model.deleteComponent(component.id, in: mask.id) }
            } label: {
                Image(systemName: "ellipsis.circle").font(.system(size: 10))
            }
            .menuStyle(.button)
            .buttonStyle(.plain)
            .menuIndicator(.hidden)
            .fixedSize()
            .foregroundStyle(Theme.secondaryLabel)
            .help(component.kind?.isAI == true ? String(
                localized: "Refine Edges, Refine Edge Brush, Delete",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : String(localized: "Delete", table: "Develop", bundle: RedlampLocalization.bundle))
            .accessibilityLabel(String(
                localized: "\(String(describing: title(index)))'s actions",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            .automationIdentifier("masks.component.\(component.id.uuidString).menu")
        }
        .foregroundStyle(selected ? Theme.value : Theme.label)
        .padding(.horizontal, 8)
        .frame(height: 26)
        .background(RoundedRectangle(cornerRadius: 6).fill(selected ? Theme.selection : .clear))
        .contentShape(Rectangle())
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title(index))
        .accessibilityAddTraits(selected ? .isSelected : [])
        .automationIdentifier("masks.component.\(component.id.uuidString)")
        .onTapGesture { model.selectedComponentID = component.id }
        .onHover { inside in
            if inside {
                model.hoveredComponentID = component.id
            } else if model.hoveredComponentID == component.id {
                model.hoveredComponentID = nil
            }
        }
        // A row taken away under the pointer, as deleting its component does, gets no hover's end
        // from SwiftUI.
        .onDisappear {
            if model.hoveredComponentID == component.id {
                model.hoveredComponentID = nil
            }
        }
        .modifier(Reorderable(payload: "redlamp.component:\(component.id.uuidString)", isEnabled: true) {
            guard let dragged = Reorderable.id(in: $0, kind: "component") else { return false }
            model.moveComponent(dragged, in: mask.id, onto: component.id)
            return true
        })
        .contextMenu {
            operations
            refinements
        }
    }

    private var operations: some View {
        ForEach(MaskOperation.allCases, id: \.self) { operation in
            Button(String(
                localized: "Set to \(developText(operation.name))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )) { model.setComponentOperation(component.id, in: mask.id, operation) }
        }
    }

    @ViewBuilder
    private var refinements: some View {
        if let kind = component.kind, kind.isAI, kind != .depthRange {
            Divider()
            Button(String(localized: "Refine Edges", table: "Develop", bundle: RedlampLocalization.bundle)) {
                Task { await model.refineEdges(
                    component.id,
                    in: mask.id,
                ) }
            }
            Button(String(localized: "Refine Edge Brush", table: "Develop", bundle: RedlampLocalization.bundle)) {
                model.startRefiningEdges(
                    component.id,
                    in: mask.id,
                )
            }
        }
    }
}
