import RedlampDesign
import RedlampEngineAPI
import SwiftUI

// Detail, Lens Corrections, Transform, Effects and Calibration. Their sliders come straight from
// the parameter schema, so any the engine doesn't render yet show dimmed with their phase.

@_spi(Harness) public struct DetailPanel: View {
    public init() {}

    public var body: some View {
        PanelSection(panel: .detail) {
            SubsectionHeader(
                title: "Sharpening",
                parameters: [.sharpenAmount, .sharpenRadius, .sharpenDetail, .sharpenMasking],
            )
            ParameterSlider(parameter: .sharpenAmount)
            ParameterSlider(parameter: .sharpenRadius)
            ParameterSlider(parameter: .sharpenDetail)
            ParameterSlider(parameter: .sharpenMasking)
            SubsectionHeader(
                title: "Noise Reduction",
                parameters: [.noiseLuminance, .noiseLuminanceDetail, .noiseLuminanceContrast],
            )
            ParameterSlider(parameter: .noiseLuminance)
            ParameterSlider(parameter: .noiseLuminanceDetail)
            ParameterSlider(parameter: .noiseLuminanceContrast)
            Spacer().frame(height: 4)
            ParameterSlider(parameter: .noiseColor)
            ParameterSlider(parameter: .noiseColorDetail)
            ParameterSlider(parameter: .noiseColorSmoothness)
        }
    }
}

@_spi(Harness) public struct LensPanel: View {
    public init() {}

    static let defringe: [ParameterID] = [
        .defringePurpleAmount, .defringePurpleHueLow, .defringePurpleHueHigh, .defringeGreenAmount,
        .defringeGreenHueLow, .defringeGreenHueHigh,
    ]

    public var body: some View {
        PanelSection(panel: .lens) {
            ParameterToggle(
                parameter: .lensRemoveChromaticAberration,
                help: String(
                    localized: "Realign red and blue fringes at edges, from the lens profile or measured from the photo",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ),
            )
            ProfileCorrectionsToggle()
            SubsectionHeader(title: "Profile", parameters: [.lensProfileDistortion, .lensProfileVignetting])
            ControlRow(label: String(localized: "Setup", table: "Develop", bundle: RedlampLocalization.bundle)) {
                LensProfileSetupPicker()
            }
            ControlRow(label: String(localized: "Make", table: "Develop", bundle: RedlampLocalization.bundle)) {
                LensProfilePicker(level: .make)
            }
            ControlRow(label: String(localized: "Model", table: "Develop", bundle: RedlampLocalization.bundle)) {
                LensProfilePicker(level: .model)
            }
            ControlRow(label: String(localized: "Profile", table: "Develop", bundle: RedlampLocalization.bundle)) {
                LensProfilePicker(level: .profile)
            }
            ParameterSlider(parameter: .lensProfileDistortion)
            ParameterSlider(parameter: .lensProfileVignetting)
            SubsectionHeader(title: "Defringe", parameters: Self.defringe)
            ForEach(Self.defringe, id: \.self) { ParameterSlider(parameter: $0) }
            SubsectionHeader(title: "Manual", parameters: [.lensDistortion, .lensVignetting, .lensVignettingMidpoint])
            ParameterSlider(parameter: .lensDistortion)
            ParameterSlider(parameter: .lensVignetting)
            ParameterSlider(parameter: .lensVignettingMidpoint)
        }
    }
}

// The reference panels' native controls, shared with the AppKit panels.

/// A checkbox for an on/off parameter (0 or 1).
struct ParameterToggle: View {
    @Environment(EditorModel.self) private var model
    let parameter: ParameterID
    let help: String

    static func isOn(_ parameter: ParameterID, in model: EditorModel) -> Bool {
        model.value(parameter) > 0.5
    }

    var body: some View {
        Toggle(developText(parameter.spec.label), isOn: Binding(
            get: { Self.isOn(parameter, in: model) },
            set: { model.setValue(parameter, $0 ? 1 : 0) },
        ))
        .disabled(model.info == nil)
        .help(help)
        .font(Theme.labelFont)
        .toggleStyle(.checkbox)
        .controlSize(.small)
    }
}

/// The lens profiles in the user's Lens Profiles folder that couldn't be read, by file, with the
/// reasons. The app supplies them from the engine's profile library, which RedlampUI can't see;
/// the Lens panel reads them as it updates for each photo.
@MainActor public enum LensProfileIssues {
    public static var current: () -> [URL: [String]] = { [:] }
}

/// Enable Profile Corrections: the lens correction the photo carries (DNG opcodes, the maker's
/// tags) or a lens profile from the user's folder, on by default from process 5. Under it, the
/// matched profile's lens, and how many profiles couldn't be read.
struct ProfileCorrectionsToggle: View {
    @Environment(EditorModel.self) private var model

    /// Whether the edit's lens correction applies at its process version.
    static func applies(in model: EditorModel) -> Bool {
        model.lensCorrection.map { model.processVersion >= $0.process } ?? false
    }

    static func isOn(in model: EditorModel) -> Bool {
        applies(in: model) && model.value(.lensProfile) > 0.5
    }

    var body: some View {
        let lens = model.lensCorrection
        let applies = Self.applies(in: model)
        let issues = LensProfileIssues.current()
        let notes = [LensPanelText.profile(lens), model.missingLensProfile, LensPanelText.issues(issues)]
            .compactMap(\.self)
        if notes.isEmpty {
            toggle(lens, applies: applies)
        } else {
            VStack(alignment: .leading, spacing: 2) {
                toggle(lens, applies: applies)
                ForEach(notes, id: \.text) { note in
                    Text(note.text)
                        .font(Theme.captionFont)
                        .foregroundStyle(Theme.secondaryLabel)
                        .lineLimit(1)
                        .truncationMode(.middle)
                        .help(note.help)
                }
            }
        }
    }

    private func toggle(_ lens: LensCorrection?, applies: Bool) -> some View {
        Toggle(
            String(localized: "Enable Profile Corrections", table: "Develop", bundle: RedlampLocalization.bundle),
            isOn: Binding(
                get: { Self.isOn(in: model) },
                set: { model.setValue(.lensProfile, $0 ? 1 : 0) },
            ),
        )
        .disabled(!applies)
        .help(LensPanelText.help(lens, applies: applies))
        .font(Theme.labelFont)
        .toggleStyle(.checkbox)
        .controlSize(.small)
    }
}

/// What the Lens panel says about the photo's lens correction and the user's lens profiles.
enum LensPanelText {
    struct Note: Equatable {
        var text: String
        var help: String
    }

    /// Enable Profile Corrections' help: where the correction comes from, or why there is none.
    static func help(_ lens: LensCorrection?, applies: Bool) -> String {
        guard let lens else { return String(
            localized: "This photo carries no lens correction",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ) }
        guard applies else {
            return String(
                localized: "Edits made before process \(String(describing: lens.process)) render without this lens correction",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        let folder = (lens.profileFolder ?? .redlamp).localizedName
        let correction = switch (lens.source, lens.profileName) {
        case let (.profile, name?):
            String(
                localized: "Distortion and vignetting corrections from the lens profile for \(name) in \(folder)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case (.profile, nil):
            String(
                localized: "Distortion and vignetting corrections from a lens profile in \(folder)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        default:
            String(
                localized: "Distortion and vignetting corrections from the \(lens.source.localizedName) file itself",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        let fringes = lens.correctsColorFringes ? String(
            localized: ", with its colour fringe correction",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ) : ""
        return correction + (lens.source == .profile ? madeOn(lens) : "") + fringes
    }

    /// The matched profile's user-supplied lens, folder and camera names remain unchanged.
    static func profile(_ lens: LensCorrection?) -> Note? {
        guard let lens, lens.source == .profile, let name = lens.profileName else { return nil }
        let folder = lens.profileFolder ?? .redlamp
        return Note(
            text: folder == .redlamp ? String(
                localized: "Profile: \(name)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "Profile: \(name) (\(folder.localizedShortName))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ),
            help: String(
                localized: "The lens profile in \(folder.localizedName) for \(name)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) + madeOn(lens),
        )
    }

    static func missing(_ choice: LensProfileChoice, onMac: Bool, standIn: LensCorrection?) -> Note {
        let name = choice.name ?? choice.fileName ?? String(
            localized: "the lens profile",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        )
        let replacement: String
        switch standIn {
        case nil:
            replacement = String(
                localized: "no lens correction",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case let lens? where lens.source == .profile:
            let lensName = lens.profileName ?? String(
                localized: "its lens",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
            replacement = String(
                localized: "the lens profile for \(lensName)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case let lens?:
            replacement = String(
                localized: "the lens correction the \(lens.source.localizedName) file carries",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        return Note(
            text: onMac ? String(
                localized: "Profile can't be used: \(name)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "Profile not on this Mac: \(name)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ),
            help: onMac ? String(
                localized: "The lens profile “\(name)” can't be used on this photo; using \(replacement)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) : String(
                localized: "The lens profile “\(name)” isn't on this Mac; using \(replacement)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ),
        )
    }

    private static func madeOn(_ lens: LensCorrection) -> String {
        lens.profileCamera.map { camera in
            "AEIOU".contains(camera.prefix(1).uppercased()) ? String(
                localized: ", made on an \(camera)",
                table: "Develop", bundle: RedlampLocalization.bundle,
            ) : String(
                localized: ", made on a \(camera)",
                table: "Develop", bundle: RedlampLocalization.bundle,
            )
        } ?? ""
    }

    /// How many profiles couldn't be read, with each file and its reasons in the help.
    static func issues(_ issues: [URL: [String]]) -> Note? {
        guard !issues.isEmpty else { return nil }
        let files = issues.map { url, reasons in "\(url.lastPathComponent): \(reasons.joined(separator: "; "))" }
        return Note(
            text: issues
                .count == 1 ? String(
                    localized: "1 lens profile couldn't be read",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ) : String(
                    localized: "\(String(describing: issues.count)) lens profiles couldn't be read",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ),
            help: ([String(
                localized: "In your Lens Profiles folder:",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )] + files.sorted()).joined(separator: "\n"),
        )
    }
}

/// Upright: Off, the automatic modes from the photo's own edges, and Guided.
struct UprightButtons: View {
    @Environment(EditorModel.self) private var model

    /// Two rows of three equal buttons, in Lightroom's order: six don't fit beside the label at
    /// the inspector's width without truncating.
    var body: some View {
        Grid(horizontalSpacing: 4, verticalSpacing: 4) {
            GridRow {
                button(
                    "Off",
                    String(
                        localized: "Remove Upright's perspective and rotation",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                ) { model.clearUpright() }
                mode(
                    .auto,
                    String(
                        localized: "Level, verticals and perspective, balanced so the result still looks natural",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                button(
                    "Guided",
                    String(
                        localized: "Draw up to four guides along edges that should be vertical or horizontal",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                ) {
                    model.isPlacingGuides.toggle()
                }
                .tint(model.isPlacingGuides ? Color.accentColor : nil)
            }
            GridRow {
                mode(
                    .level,
                    String(
                        localized: "Level the photo by its horizontal and vertical edges",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                mode(
                    .vertical,
                    String(
                        localized: "Level the photo and make converging verticals parallel",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                mode(
                    .full,
                    String(
                        localized: "Level the photo, make verticals parallel and horizontals level",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
            }
        }
    }

    private func mode(_ mode: UprightMode, _ help: String) -> some View {
        button(mode.name, help) { model.applyUpright(mode) }
            .disabled(model.info == nil)
    }

    private func button(_ title: String, _ help: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title).lineLimit(1).frame(maxWidth: .infinity)
        }
        .buttonStyle(.bordered)
        .controlSize(.mini)
        .help(help)
    }
}

struct VignetteStylePicker: View {
    var body: some View {
        Picker(
            String(localized: "Style", table: "Develop", bundle: RedlampLocalization.bundle),
            selection: .constant(0),
        ) {
            Text(String(localized: "Highlight Priority", table: "Develop", bundle: RedlampLocalization.bundle)).tag(0)
        }
        .labelsHidden()
        .controlSize(.small)
        .disabled(true)
    }
}

/// The Frame border (`ParameterID.frameStyle`), as a menu of its styles.
struct FrameStylePicker: View {
    @Environment(EditorModel.self) private var model

    static func style(in model: EditorModel) -> Int {
        Int(model.value(.frameStyle).rounded())
    }

    var body: some View {
        Picker(String(localized: "Style", table: "Develop", bundle: RedlampLocalization.bundle), selection: Binding(
            get: { Self.style(in: model) },
            set: { model.setValue(.frameStyle, Double($0)) },
        )) {
            ForEach(FrameStyle.allCases, id: \.rawValue) { Text(developText($0.name)).tag($0.rawValue) }
        }
        .labelsHidden()
        .controlSize(.small)
    }
}

/// The edit's process version (Lightroom's Process): newer ones render better, and edits keep
/// the one they were made with until moved on here.
struct ProcessVersion: View {
    @Environment(EditorModel.self) private var model

    static func version(in model: EditorModel) -> Int {
        model.processVersion
    }

    var body: some View {
        let current = EditRecipe.currentProcessVersion
        let version = Self.version(in: model)
        if version > current {
            Text(String(
                localized: "Version \(String(describing: version)) (newer Redlamp)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )).font(Theme.labelFont).foregroundStyle(Theme.value)
        } else {
            Picker(
                String(localized: "Process", table: "Develop", bundle: RedlampLocalization.bundle),
                selection: Binding(get: { version }, set: { model.setProcessVersion($0) }),
            ) {
                ForEach((1 ... current).reversed(), id: \.self) { number in
                    Text(number == current ? String(
                        localized: "Version \(String(describing: number)) (Current)",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ) : String(
                        localized: "Version \(String(describing: number))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )).tag(number)
                }
            }
            .labelsHidden()
            .controlSize(.small)
            .disabled(model.info == nil)
            .help(String(
                localized: "How the photo renders. Edits keep the version they were made with; newer versions render better",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }
}

@_spi(Harness) public struct TransformPanel: View {
    public init() {}

    public var body: some View {
        PanelSection(panel: .transform) {
            ControlRow(label: String(localized: "Upright", table: "Develop", bundle: RedlampLocalization.bundle)) {
                UprightButtons()
            }
            SubsectionHeader(title: "Manual", parameters: PanelID.transform.parameters)
            ForEach(PanelID.transform.parameters, id: \.self) { ParameterSlider(parameter: $0) }
        }
    }
}

@_spi(Harness) public struct EffectsPanel: View {
    public init() {}

    public var body: some View {
        PanelSection(panel: .effects) {
            SubsectionHeader(title: "Post-Crop Vignetting", parameters: [
                .vignetteAmount, .vignetteMidpoint, .vignetteRoundness, .vignetteFeather, .vignetteHighlights,
            ])
            ControlRow(label: String(localized: "Style", table: "Develop", bundle: RedlampLocalization.bundle)) {
                VignetteStylePicker()
            }
            ParameterSlider(parameter: .vignetteAmount)
            ParameterSlider(parameter: .vignetteMidpoint)
            ParameterSlider(parameter: .vignetteRoundness)
            ParameterSlider(parameter: .vignetteFeather)
            ParameterSlider(parameter: .vignetteHighlights)
            SubsectionHeader(title: "Grain", parameters: [.grainAmount, .grainSize, .grainRoughness, .grainColor])
            ParameterSlider(parameter: .grainAmount)
            ParameterSlider(parameter: .grainSize)
            ParameterSlider(parameter: .grainRoughness)
            ParameterSlider(parameter: .grainColor)
            SubsectionHeader(title: "Halation", parameters: [.halationAmount, .halationSize])
            ParameterSlider(parameter: .halationAmount)
            ParameterSlider(parameter: .halationSize)
            SubsectionHeader(title: "Bloom", parameters: [.bloomAmount, .bloomSize])
            ParameterSlider(parameter: .bloomAmount)
            ParameterSlider(parameter: .bloomSize)
            SubsectionHeader(title: "Light Leak", parameters: [.leakAmount, .leakWarmth, .leakVariation])
            ParameterSlider(parameter: .leakAmount)
            ParameterSlider(parameter: .leakWarmth)
            ParameterSlider(parameter: .leakVariation)
            SubsectionHeader(title: "Dust & Scratches", parameters: [.dustAmount, .scratchAmount])
            ParameterSlider(parameter: .dustAmount)
            ParameterSlider(parameter: .scratchAmount)
            FrameOverPhotoSection()
            SubsectionHeader(title: "Camera Recipe", parameters: PanelID.cameraRecipeParameters)
            FirmwareModelControls()
            ForEach(PanelID.cameraRecipeParameters, id: \.self) { ParameterSlider(parameter: $0) }
        }
    }
}

@_spi(Harness) public struct CalibrationPanel: View {
    public init() {}

    public var body: some View {
        PanelSection(panel: .calibration) {
            ControlRow(label: String(localized: "Process", table: "Develop", bundle: RedlampLocalization.bundle)) {
                ProcessVersion()
            }
            SubsectionHeader(title: "Shadows", parameters: [.calibrationShadowsTint])
            ParameterSlider(parameter: .calibrationShadowsTint)
            SubsectionHeader(title: "Red Primary", parameters: [.calibrationRedHue, .calibrationRedSaturation])
            ParameterSlider(parameter: .calibrationRedHue)
            ParameterSlider(parameter: .calibrationRedSaturation)
            SubsectionHeader(title: "Green Primary", parameters: [.calibrationGreenHue, .calibrationGreenSaturation])
            ParameterSlider(parameter: .calibrationGreenHue)
            ParameterSlider(parameter: .calibrationGreenSaturation)
            SubsectionHeader(title: "Blue Primary", parameters: [.calibrationBlueHue, .calibrationBlueSaturation])
            ParameterSlider(parameter: .calibrationBlueHue)
            ParameterSlider(parameter: .calibrationBlueSaturation)
        }
    }
}

@_spi(Harness) public enum DevelopPanels {
    /// Shows the SwiftUI panels instead of the AppKit ones, for side-by-side measurements.
    /// Set before the window appears.
    @MainActor public static var usesSwiftUI = false
}

/// The Develop panels as SwiftUI views: the reference the AppKit panels are matched
/// against, pixel for pixel, in the harness.
@_spi(Harness) public struct SwiftUIDevelopPanels: View {
    public init() {}

    public var body: some View {
        LazyVStack(spacing: Theme.panelCardGap) {
            BasicPanel()
            ToneCurvePanel()
            ColorMixerPanel()
            ColorGradingPanel()
            DetailPanel()
            LensPanel()
            TransformPanel()
            EffectsPanel()
            CalibrationPanel()
            BorderPanel()
        }
        .padding(.horizontal, Theme.panelCardMargin)
        .padding(.top, Theme.panelCardGap)
        .padding(.bottom, Theme.panelCardMargin)
    }
}

/// The right-hand column in SwiftUI: the reference the AppKit column (`InspectorColumnView`)
/// is checked against.
@_spi(Harness) public struct InspectorView: View {
    @Environment(EditorModel.self) private var model

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 10) {
                HistogramView()
                ToolStrip()
            }
            .padding(.horizontal, 12)
            .padding(.top, 10)
            .padding(.bottom, 10)

            Rectangle().fill(Theme.divider).frame(height: 1)

            ScrollView {
                if model.activeTool == .edit {
                    SwiftUIDevelopPanels()
                } else if model.activeTool == .masking {
                    MasksPanel()
                } else if model.activeTool == .crop {
                    CropToolPanel()
                    ParameterSlider(parameter: .cropAngle)
                        .padding(.horizontal, Theme.panelPadding)
                } else {
                    PlannedToolCard(tool: model.activeTool)
                }
            }
            .overlayScrollers()
            .scrollIndicators(.automatic)

            Rectangle().fill(Theme.divider).frame(height: 1)
            InspectorFooter()
        }
    }
}

/// Previous and Reset, under the panels.
struct InspectorFooter: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        HStack {
            Button(String(localized: "Previous", table: "Develop", bundle: RedlampLocalization.bundle)) {
                model.pasteFromPrevious()
            }
            .disabled(model.previousSelection == nil || model.info == nil)
            .help(String(
                localized: "Apply the previously viewed photo's settings (⌥⌘V)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            Spacer()
            Button(String(localized: "Reset", table: "Develop", bundle: RedlampLocalization.bundle)) { model.resetAll()
            }
            .disabled(model.info == nil)
            .help(String(
                localized: "Reset all settings (⇧⌘R)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
        }
        .controlSize(.small)
        .padding(10)
    }
}
