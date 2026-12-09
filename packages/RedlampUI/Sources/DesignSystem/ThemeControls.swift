import RedlampDesign
import SwiftUI

/// Theme, appearance and tint, compact, for the toolbar's Theme popover and the harness;
/// with `transparency`, the panels' transparency too.
public struct ThemeControls: View {
    @Binding var theme: ThemeSelection
    var transparency: Binding<Double>?

    public init(theme: Binding<ThemeSelection>, transparency: Binding<Double>? = nil) {
        _theme = theme
        self.transparency = transparency
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            ThemePicker(selection: $theme)
                .labelsHidden()
            Picker(
                String(localized: "Appearance", table: "Design", bundle: DesignLocalization.bundle),
                selection: $theme.appearance,
            ) {
                Label(
                    String(localized: "Dark", table: "Design", bundle: DesignLocalization.bundle),
                    systemImage: "moon.fill",
                ).tag(ThemeAppearance.dark)
                Label(
                    String(localized: "Light", table: "Design", bundle: DesignLocalization.bundle),
                    systemImage: "sun.max.fill",
                ).tag(ThemeAppearance.light)
            }
            .labelsHidden()
            .pickerStyle(.segmented)
            .help(String(
                localized: "Dark or light half of the theme",
                table: "Design",
                bundle: DesignLocalization.bundle,
            ))
            VStack(alignment: .leading, spacing: 2) {
                Text(String(localized: "Tint", table: "Settings", bundle: RedlampLocalization.bundle)).font(.callout)
                TintSlider(tint: $theme.tint)
            }
            if let transparency {
                VStack(alignment: .leading, spacing: 2) {
                    Text(String(localized: "Transparency", table: "Design", bundle: DesignLocalization.bundle))
                        .font(.callout)
                    TransparencySlider(transparency: transparency)
                }
            }
            Toggle(
                String(localized: "Tint native controls", table: "Design", bundle: DesignLocalization.bundle),
                isOn: $theme.tintsNativeControls,
            )
            .toggleStyle(.checkbox)
            .font(.callout)
            .help(String(
                localized: "Checkboxes, segmented pickers and buttons take the theme's accent instead of the system one",
                table: "Design",
                bundle: DesignLocalization.bundle,
            ))
        }
    }
}

/// The theme menu, each entry with its swatch.
public struct ThemePicker: View {
    @Binding var selection: ThemeSelection

    public init(selection: Binding<ThemeSelection>) {
        _selection = selection
    }

    public var body: some View {
        Picker(
            String(localized: "Theme", table: "Design", bundle: DesignLocalization.bundle),
            selection: $selection.familyID,
        ) {
            ForEach(ThemeCatalog.families) { family in
                Label {
                    Text(family.localizedDisplayName)
                } icon: {
                    ThemeDot(family: family, appearance: selection.appearance).image
                }
                .tag(family.id)
            }
        }
        .pickerStyle(.menu)
        .help(String(
            localized: "The theme the panels are drawn in",
            table: "Design",
            bundle: DesignLocalization.bundle,
        ))
    }
}

/// How much of the theme's hue to keep, with its percentage. It edits a draft and commits
/// on release, since every commit rebuilds the panels.
public struct TintSlider: View {
    @Binding var tint: Double
    @State private var draft: Double?

    public init(tint: Binding<Double>) {
        _tint = tint
    }

    public var body: some View {
        HStack(spacing: 8) {
            Slider(
                value: Binding(get: { draft ?? tint }, set: { draft = $0 }),
                in: 0 ... 1,
                onEditingChanged: { editing in
                    if !editing, let draft {
                        tint = draft
                        self.draft = nil
                    }
                },
            )
            .controlSize(.small)
            Text("\(Int(((draft ?? tint) * 100).rounded())) %")
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .help(String(
            localized: "How much of the theme's hue to keep. 0 % keeps its tones in neutral grey.",
            table: "Design",
            bundle: DesignLocalization.bundle,
        ))
    }
}

/// How much of the system's blurred glass shows through the floating panels, with its
/// percentage. It only recolors the panels, so it applies live.
public struct TransparencySlider: View {
    @Binding var transparency: Double

    public init(transparency: Binding<Double>) {
        _transparency = transparency
    }

    public var body: some View {
        HStack(spacing: 8) {
            Slider(value: $transparency, in: 0 ... 1)
                .controlSize(.small)
            Text("\(Int((transparency * 100).rounded())) %")
                .monospacedDigit()
                .foregroundStyle(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
        .help(String(
            localized: "How much of the blurred window background shows through the panels. 0 % paints them solid.",
            table: "Design",
            bundle: DesignLocalization.bundle,
        ))
    }
}

/// A theme reduced to a dot: its panel, its label tone and its accent.
public struct ThemeDot: View {
    let family: ThemeFamily
    let appearance: ThemeAppearance
    var size: CGFloat

    public init(family: ThemeFamily, appearance: ThemeAppearance, size: CGFloat = 14) {
        self.family = family
        self.appearance = appearance
        self.size = size
    }

    public var body: some View {
        let tokens = ThemeMapping.tokens(for: family, appearance: appearance, tint: 1)
        let accent = tokens.accent ?? tokens.editedDot
        Circle()
            .fill(LinearGradient(
                colors: [tokens.panelBackground.color, tokens.value.color, accent.color],
                startPoint: .topLeading,
                endPoint: .bottomTrailing,
            ))
            .overlay(Circle().strokeBorder(.gray.opacity(0.5), lineWidth: 0.5))
            .frame(width: size, height: size)
    }

    /// The dot as an image, since menus draw only images and text.
    @MainActor public var image: Image {
        let renderer = ImageRenderer(content: self)
        renderer.scale = 2
        return renderer.nsImage.map { Image(nsImage: $0) } ?? Image(systemName: "circle.fill")
    }
}
