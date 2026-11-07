import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// A group of Point Color's sliders under its header, as both Color Mixer panels show them.
struct PointColorGroup: Identifiable {
    let title: String
    let parameters: [ParameterID]

    var id: String {
        title
    }

    static let all = [
        PointColorGroup(
            title: "Shift",
            parameters: [.pointColorHueShift, .pointColorSaturationShift, .pointColorLuminanceShift],
        ),
        PointColorGroup(
            title: "Uniformity",
            parameters: [.pointColorHueUniformity, .pointColorSaturationUniformity, .pointColorLuminanceUniformity],
        ),
        PointColorGroup(
            title: "Range",
            parameters: [
                .pointColorHueRange, .pointColorSaturationRange, .pointColorLuminanceRange, .pointColorSmoothness,
            ],
        ),
    ]

    /// A slider's label under its group's header: "Hue" under Shift.
    static func label(_ parameter: ParameterID) -> String {
        switch parameter {
        case .pointColorHueShift, .pointColorHueUniformity, .pointColorHueRange: "Hue"
        case .pointColorSaturationShift, .pointColorSaturationUniformity, .pointColorSaturationRange: "Saturation"
        case .pointColorLuminanceShift, .pointColorLuminanceUniformity, .pointColorLuminanceRange: "Luminance"
        default: parameter.spec.label
        }
    }
}

/// Point Color's eyedropper, the target's swatches (up to eight, the selected one ringed) and the
/// button that deletes the selected one; in a mask, a button that adds a swatch of its own colour.
struct PointColorSwatches: View {
    var ownColor = false
    @Environment(EditorModel.self) private var model

    var body: some View {
        let swatches = model.pointColorSwatches
        let selected = model.selectedPointColorSwatch?.id
        let full = swatches.count >= PointColorSwatch.maximumSwatches
        HStack(spacing: 4) {
            Button {
                model.pointColorEyedropperActive.toggle()
            } label: {
                Image(systemName: "eyedropper")
                    .font(.system(size: 12))
                    .frame(width: 22, height: 20)
                    .foregroundStyle(model.pointColorEyedropperActive ? Theme.accent : Theme.label)
                    .background(RoundedRectangle(cornerRadius: 5)
                        .fill(model.pointColorEyedropperActive ? Theme.selection : .clear))
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("pointColor.eyedropper")
            .help(full
                ? String(
                    localized: "Point Color Selector: click the photo to pick the selected swatch's colour again",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Point Color Selector: click a colour on the photo to add a swatch",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))

            if ownColor {
                Button {
                    model.addMaskColorSwatch()
                } label: {
                    Image(systemName: "person.crop.circle.badge.plus")
                        .font(.system(size: 12))
                        .frame(width: 22, height: 20)
                        .foregroundStyle(Theme.label)
                }
                .buttonStyle(.plain)
                .disabled(full)
                .accessibilityIdentifier("pointColor.maskColor")
                .help(String(
                    localized: "Add a swatch of the mask's own colour: the median of the colours under it, for each photo",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            }

            ForEach(swatches) { swatch in
                Button {
                    model.selectedPointColorSwatchID = swatch.id
                } label: {
                    Circle()
                        .fill(swatch.displayColor)
                        .frame(width: 14, height: 14)
                        .overlay(
                            Circle()
                                .strokeBorder(Color.white, lineWidth: swatch.id == selected ? 2 : 0)
                                .padding(-3),
                        )
                        .frame(width: 22, height: 22)
                }
                .buttonStyle(.plain)
                .help(String(
                    localized: "A Point Color swatch: click to edit it",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            }

            Spacer(minLength: 0)

            Button {
                if let selected {
                    model.deletePointColorSwatch(selected)
                }
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 11))
                    .frame(width: 22, height: 20)
                    .foregroundStyle(Theme.label)
            }
            .buttonStyle(.plain)
            .disabled(selected == nil)
            .accessibilityIdentifier("pointColor.delete")
            .help(String(localized: "Delete the selected swatch", table: "Develop", bundle: RedlampLocalization.bundle))
        }
        .frame(minHeight: 26)
    }
}

/// A mask's Point Color section in the SwiftUI Masking panel: its swatches, and once it has one,
/// the selected swatch's sliders.
struct MaskPointColor: View {
    let mask: MaskOutline

    var body: some View {
        SubsectionHeader(title: "Point Color", parameters: ParameterID.pointColorParameters)
        PointColorSwatches(ownColor: true)
            .padding(.bottom, 2)
        if mask.hasPointColor {
            ForEach(PointColorGroup.all) { group in
                ForEach(group.parameters, id: \.self) { parameter in
                    ParameterSlider(parameter: parameter)
                }
                Spacer().frame(height: 4)
            }
            PointColorVisualizeToggle()
        }
    }
}

/// Visualize Range: what the selected swatch selects shows in colour, and the rest in grey.
struct PointColorVisualizeToggle: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        @Bindable var model = model
        Toggle(
            String(localized: "Visualize Range", table: "Develop", bundle: RedlampLocalization.bundle),
            isOn: $model.visualizePointColorRange,
        )
        .toggleStyle(.checkbox)
        .font(Theme.labelFont)
        .disabled(model.selectedPointColorSwatch == nil)
        .help(String(
            localized: "Show what the selected swatch selects in colour, and the rest of the photo in grey",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
    }
}

extension PointColorSwatch {
    /// The swatch's colour on screen; a mask's own colour, measured for each render, shows as grey.
    var displayColor: SwiftUI.Color {
        if case let .oklch(value) = color {
            return value.displayColor
        }
        return .gray
    }
}

extension OKLCh {
    /// The colour on screen, clipped to sRGB.
    var displayColor: Color {
        let rgb = clippedLinearSRGB
        return Color(.sRGBLinear, red: rgb.x, green: rgb.y, blue: rgb.z)
    }
}
