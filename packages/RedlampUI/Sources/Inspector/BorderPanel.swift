import AppKit
import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// The Border panel's style menu.
struct BorderStylePicker: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        Picker(String(localized: "Style", table: "Develop", bundle: RedlampLocalization.bundle), selection: Binding(
            get: { model.borderStyle.rawValue },
            set: { model.setBorderStyle(BorderStyle(rawValue: $0) ?? .none) },
        )) {
            ForEach(BorderStyle.allCases, id: \.rawValue) { style in
                Text(developText(style.name)).tag(style.rawValue)
                if style == .none || style == .plain || style == .mediumFormat || style == .instantWide
                    || style == .slideMountPlastic {
                    Divider()
                }
            }
        }
        .labelsHidden()
        .controlSize(.small)
        .accessibilityIdentifier("border.style")
    }
}

/// The Border panel's controls below Style, as the style needs them: a plain border's shape, size,
/// position and keyline; a card's or mount's colour; film's edge print; Crop to Format.
struct BorderOptions: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        let style = model.borderStyle
        let shape = BorderShape(rawValue: Int(model.value(.borderShape).rounded())) ?? .even
        VStack(alignment: .leading, spacing: Metrics.panelRowSpacing) {
            if style.isShaped {
                ControlRow(label: String(localized: "Shape", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    BorderShapePicker()
                }
                if shape != .even {
                    ControlRow(label: String(
                        localized: "Orientation",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )) { BorderOrientationPicker() }
                }
                if shape == .custom {
                    ParameterSlider(parameter: .borderRatioWidth)
                    ParameterSlider(parameter: .borderRatioHeight)
                }
                ParameterSlider(parameter: .borderSize)
                ParameterSlider(parameter: .borderOffsetY)
                ParameterSlider(parameter: .borderOffsetX)
            }
            if style.usesColor {
                ControlRow(label: String(localized: "Color", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    BorderColorControl(keyline: false)
                }
            }
            if style.isShaped {
                SubsectionHeader(title: "Keyline", parameters: [
                    .borderKeylineWidth, .borderKeylineGap, .borderKeylineRed, .borderKeylineGreen, .borderKeylineBlue,
                ])
                ParameterSlider(parameter: .borderKeylineWidth)
                ParameterSlider(parameter: .borderKeylineGap)
                ControlRow(label: String(localized: "Color", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    BorderColorControl(keyline: true)
                }
            }
            if style.isFilm {
                ControlRow(label: String(
                    localized: "Edge Print",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )) {
                    Toggle(
                        String(localized: "Edge Print", table: "Develop", bundle: RedlampLocalization.bundle),
                        isOn: Binding(
                            get: { model.value(.borderEdgePrint) > 0.5 },
                            set: { model.setValue(.borderEdgePrint, $0 ? 1 : 0) },
                        ),
                    )
                    .labelsHidden()
                    .controlSize(.small)
                    .help(String(
                        localized: "The frame number, and the film's name when the Base Look is a film stock",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                }
                ParameterSlider(parameter: .borderFrameNumber)
            }
            if style.formatAspect != nil {
                ControlRow(label: String(localized: "Crop", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    Button(String(localized: "Crop to Format", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        model.cropToBorderFormat()
                    }
                    .controlSize(.small)
                    .help(String(
                        localized: "Crop the photo to the frame's own shape",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .accessibilityIdentifier("border.cropToFormat")
                }
            }
        }
    }
}

struct BorderShapePicker: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        Picker(String(localized: "Shape", table: "Develop", bundle: RedlampLocalization.bundle), selection: Binding(
            get: { Int(model.value(.borderShape).rounded()) },
            set: { model.setBorderShape(BorderShape(rawValue: $0) ?? .even) },
        )) {
            ForEach(BorderShape.allCases, id: \.rawValue) { shape in
                Text(developText(shape.name)).tag(shape.rawValue)
                if shape == .even || shape == .nineBySixteen || shape == .aPaper {
                    Divider()
                }
            }
        }
        .labelsHidden()
        .controlSize(.small)
        .help(String(
            localized: "The canvas's shape: Even adds the same margin on every side",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
        .accessibilityIdentifier("border.shape")
    }
}

struct BorderOrientationPicker: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        Picker(
            String(localized: "Orientation", table: "Develop", bundle: RedlampLocalization.bundle),
            selection: Binding(
                get: { Int(model.value(.borderOrientation).rounded()) },
                set: { model.setBorderOrientation(BorderOrientation(rawValue: $0) ?? .matchPhoto) },
            ),
        ) {
            Text(String(localized: "Photo", table: "Develop", bundle: RedlampLocalization.bundle))
                .tag(BorderOrientation.matchPhoto.rawValue)
            Text(String(localized: "Portrait", table: "Develop", bundle: RedlampLocalization.bundle))
                .tag(BorderOrientation.portrait.rawValue)
            Text(String(
                localized: "border.orientation.landscape",
                defaultValue: "Landscape",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )).tag(BorderOrientation.landscape.rawValue)
        }
        .pickerStyle(.segmented)
        .labelsHidden()
        .controlSize(.small)
        .help(String(
            localized: "Photo turns the canvas with the photo; Portrait keeps every photo of a set on a tall canvas",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
        .accessibilityIdentifier("border.orientation")
    }
}

/// White, Paper, Grey and Black, and a colour well; the colour panel's magnifier picks a colour from
/// the photo.
struct BorderColorControl: View {
    let keyline: Bool
    @Environment(EditorModel.self) private var model

    var body: some View {
        let current = model.borderColor(keyline: keyline)
        HStack(spacing: 5) {
            ForEach(BorderColor.swatches, id: \.0) { name, color in
                Button {
                    model.setBorderColor(color, keyline: keyline)
                } label: {
                    Circle()
                        .fill(Color(.sRGB, red: color.red / 255, green: color.green / 255, blue: color.blue / 255))
                        .overlay(Circle().strokeBorder(
                            current == color ? Theme.accent : Theme.secondaryLabel,
                            lineWidth: current == color ? 2 : 0.5,
                        ))
                        .frame(width: 14, height: 14)
                }
                .buttonStyle(.plain)
                .help(name)
                .accessibilityLabel(name)
                .accessibilityIdentifier("border.\(keyline ? "keyline" : "color").\(name.lowercased())")
            }
            ColorPicker(
                String(localized: "Custom", table: "Develop", bundle: RedlampLocalization.bundle),
                selection: Binding(
                    get: { Color(.sRGB, red: current.red / 255, green: current.green / 255, blue: current.blue / 255) },
                    set: { color in
                        guard let srgb = NSColor(color).usingColorSpace(.sRGB) else { return }
                        model.setBorderColor(
                            BorderColor(
                                red: srgb.redComponent * 255,
                                green: srgb.greenComponent * 255,
                                blue: srgb.blueComponent * 255,
                            ),
                            keyline: keyline,
                        )
                    },
                ),
                supportsOpacity: false,
            )
            .labelsHidden()
            .controlSize(.small)
            .help(String(
                localized: "Any colour; the colour panel's magnifier picks one from the photo",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }
}

/// TON-25's frame, drawn over the photo's edges: shown only on the edits that have one, with Move
/// to Border to put the nearest border around the photo instead.
struct FrameOverPhotoSection: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        if model.hasFrameOverPhoto {
            VStack(alignment: .leading, spacing: Metrics.panelRowSpacing) {
                SubsectionHeader(title: "Frame", parameters: [.frameStyle, .frameSize])
                ControlRow(label: String(localized: "Style", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    FrameStylePicker()
                }
                ParameterSlider(parameter: .frameSize)
                ControlRow(label: "") {
                    Button(String(localized: "Move to Border", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        model.moveFrameToBorder()
                    }
                    .controlSize(.small)
                    .help(String(
                        localized: "This frame covers the photo's edges; a border goes around the photo instead",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .accessibilityIdentifier("effects.moveFrameToBorder")
                }
            }
        }
    }
}

@_spi(Harness) public struct BorderPanel: View {
    public init() {}

    public var body: some View {
        PanelSection(panel: .border) {
            ControlRow(label: String(localized: "Style", table: "Develop", bundle: RedlampLocalization.bundle)) {
                BorderStylePicker()
            }
            BorderOptions()
        }
    }
}
