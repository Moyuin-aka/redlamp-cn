import AppKit
import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// The Settings window (⌘,): one tab per section, each a grouped form.
public struct SettingsView: View {
    /// Where donations go. App Review rejects links to outside payment, so an App Store build needs a tip jar instead.
    public static let supportURL = URL(string: "https://ko-fi.com/pdcgomes")!

    @Bindable var theme: ThemeSettings
    let engine: (any EditingEngine)?
    let library: LibraryService?
    let recipes: RecipeCatalog?
    let checksForUpdates: Binding<Bool>?
    let showsWhatsNew: Binding<Bool>?

    /// `library` is the library, when it's on. `recipes` is the editor's, whose firmware model the
    /// Experimental tab reports on. `checksForUpdates` is Sparkle's automatic-check setting, from
    /// builds that update themselves; the app passes it in because this package doesn't link
    /// Sparkle. `showsWhatsNew` is whether What's New opens after an update, in those builds too.
    public init(
        theme: ThemeSettings, engine: (any EditingEngine)? = nil, library: LibraryService? = nil,
        recipes: RecipeCatalog? = nil, checksForUpdates: Binding<Bool>? = nil, showsWhatsNew: Binding<Bool>? = nil,
    ) {
        self.theme = theme
        self.engine = engine
        self.library = library
        self.recipes = recipes
        self.checksForUpdates = checksForUpdates
        self.showsWhatsNew = showsWhatsNew
    }

    public var body: some View {
        TabView {
            Tab(
                String(localized: "Appearance", table: "Settings", bundle: RedlampLocalization.bundle),
                systemImage: "paintpalette",
            ) {
                AppearanceSettings(theme: theme)
            }
            if let library {
                Tab(
                    String(localized: "Library", table: "Settings", bundle: RedlampLocalization.bundle),
                    systemImage: "photo.stack",
                ) {
                    LibrarySettings(library: library)
                }
            }
            Tab(
                String(localized: "Import", table: "Settings", bundle: RedlampLocalization.bundle),
                systemImage: "sdcard",
            ) {
                ImportSettingsView(preferences: .shared)
            }
            Tab(
                String(localized: "Shortcuts", table: "Settings", bundle: RedlampLocalization.bundle),
                systemImage: "keyboard",
            ) {
                ShortcutsSettings()
            }
            if let engine {
                Tab(
                    String(localized: "Models", table: "Settings", bundle: RedlampLocalization.bundle),
                    systemImage: "cpu",
                ) {
                    ModelsSettings(engine: engine)
                }
            }
            Tab(
                String(localized: "Experimental", table: "Settings", bundle: RedlampLocalization.bundle),
                systemImage: "flask",
            ) {
                FirmwareModelSettings(recipes: recipes)
            }
            Tab(
                String(localized: "Privacy", table: "Settings", bundle: RedlampLocalization.bundle),
                systemImage: "hand.raised",
            ) {
                PrivacySettings(activityLog: .shared)
            }
            Tab(
                String(localized: "About", table: "Settings", bundle: RedlampLocalization.bundle),
                systemImage: "info.circle",
            ) {
                AboutSettings(checksForUpdates: checksForUpdates, showsWhatsNew: showsWhatsNew, engine: engine)
            }
        }
        .frame(width: 500)
    }
}

private struct AppearanceSettings: View {
    @Bindable var theme: ThemeSettings

    var body: some View {
        Form {
            Section {
                ThemePicker(selection: $theme.selection)
                Picker(
                    String(localized: "Appearance", table: "Settings", bundle: RedlampLocalization.bundle),
                    selection: $theme.selection.appearance,
                ) {
                    Label(
                        String(localized: "Dark", table: "Settings", bundle: RedlampLocalization.bundle),
                        systemImage: "moon.fill",
                    ).tag(ThemeAppearance.dark)
                    Label(
                        String(localized: "Light", table: "Settings", bundle: RedlampLocalization.bundle),
                        systemImage: "sun.max.fill",
                    ).tag(ThemeAppearance.light)
                }
                .pickerStyle(.segmented)
                LabeledContent(String(localized: "Tint", table: "Settings", bundle: RedlampLocalization.bundle)) {
                    TintSlider(tint: $theme.selection.tint)
                }
            } footer: {
                Text(String(localized: """
                Neutral is Redlamp's own grey, which never tints your judgment of color. \
                Lower the tint to keep a theme's tones without its hue.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
            Section {
                LabeledContent(String(
                    localized: "Transparency",
                    table: "Settings",
                    bundle: RedlampLocalization.bundle,
                )) {
                    TransparencySlider(transparency: $theme.panelTransparency)
                }
            } footer: {
                Text(String(localized: """
                How much of the blurred window background shows through the panels and the \
                filmstrip. At 0 % they are solid, so a zoomed-in photo passing beneath them \
                can't tint them. Reduce Transparency in Accessibility settings makes them solid.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
            Section {
                Toggle(
                    String(localized: "Tint native controls", table: "Settings", bundle: RedlampLocalization.bundle),
                    isOn: $theme.selection.tintsNativeControls,
                )
            } footer: {
                Text(String(localized: """
                Checkboxes, segmented pickers and buttons take the theme's accent \
                instead of the one chosen in System Settings.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
            CommandPaletteThemeSettings(theme: theme)
            Section {
                Toggle(
                    String(localized: "Hide automatically", table: "Settings", bundle: RedlampLocalization.bundle),
                    isOn: Bindable(FilmstripPreference.shared).hidesAutomatically,
                )
                .accessibilityIdentifier("settings.filmstrip.hide-automatically")
                Toggle(
                    String(localized: "Show info line", table: "Settings", bundle: RedlampLocalization.bundle),
                    isOn: Bindable(FilmstripPreference.shared).showsInfoLine,
                )
                .accessibilityIdentifier("settings.filmstrip.info-line")
                Picker(
                    String(localized: "Thumbnails", table: "Settings", bundle: RedlampLocalization.bundle),
                    selection: Binding(
                        get: { FilmstripSize(cellHeight: FilmstripPreference.shared.cellHeight) },
                        set: { size in size.map { FilmstripPreference.shared.resize(to: $0.cellHeight) } },
                    ),
                ) {
                    Text(String(localized: "Small", table: "Settings", bundle: RedlampLocalization.bundle))
                        .tag(FilmstripSize?.some(.small))
                    Text(String(localized: "Medium", table: "Settings", bundle: RedlampLocalization.bundle))
                        .tag(FilmstripSize?.some(.medium))
                    Text(String(localized: "Large", table: "Settings", bundle: RedlampLocalization.bundle))
                        .tag(FilmstripSize?.some(.large))
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("settings.filmstrip.size")
            } header: {
                Text(String(localized: "Filmstrip", table: "Settings", bundle: RedlampLocalization.bundle))
            } footer: {
                Text(String(localized: """
                The filmstrip slides in when the pointer reaches the bottom of the window, and away \
                once it leaves. Turned off, the filmstrip stays up and the photo is fitted above it. \
                The info line shows the folder, the count and the open photo above the thumbnails; \
                hidden, a selection's Sync, a sync's progress and a focus stack found show at the \
                filmstrip's top edge. Drag that edge to size the thumbnails between Small and Large. \
                View › Filmstrip and the filmstrip's own menu change these too.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
        }
        .overlayScrollers()
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// The command palette's theme: the app's, or one of its own from the same themes.
private struct CommandPaletteThemeSettings: View {
    @Bindable var theme: ThemeSettings

    var body: some View {
        Section {
            Picker(
                String(localized: "Theme", table: "Settings", bundle: RedlampLocalization.bundle),
                selection: Binding(
                    get: { theme.paletteSelection != nil },
                    // Starts from the app's theme, so choosing one changes only what's picked.
                    set: { theme.paletteSelection = $0 ? (theme.paletteSelection ?? theme.selection) : nil },
                ),
            ) {
                Text(String(localized: "Same as the app", table: "Settings", bundle: RedlampLocalization.bundle))
                    .tag(false)
                Text(String(localized: "Its own", table: "Settings", bundle: RedlampLocalization.bundle)).tag(true)
            }
            .pickerStyle(.segmented)
            if theme.paletteSelection != nil {
                ThemePicker(selection: paletteSelection)
                Picker(
                    String(localized: "Appearance", table: "Settings", bundle: RedlampLocalization.bundle),
                    selection: paletteSelection.appearance,
                ) {
                    Label(
                        String(localized: "Dark", table: "Settings", bundle: RedlampLocalization.bundle),
                        systemImage: "moon.fill",
                    ).tag(ThemeAppearance.dark)
                    Label(
                        String(localized: "Light", table: "Settings", bundle: RedlampLocalization.bundle),
                        systemImage: "sun.max.fill",
                    ).tag(ThemeAppearance.light)
                }
                .pickerStyle(.segmented)
                LabeledContent(String(localized: "Tint", table: "Settings", bundle: RedlampLocalization.bundle)) {
                    TintSlider(tint: paletteSelection.tint)
                }
            }
        } header: {
            Text(String(localized: "Command Palette", table: "Settings", bundle: RedlampLocalization.bundle))
        } footer: {
            Text(String(localized: """
            The command palette (⌘K) floats over the photo. Give it its own theme to set it \
            apart from the panels, for example a light palette over a dark editor.
            """, table: "Settings", bundle: RedlampLocalization.bundle))
                .formFooter()
        }
    }

    private var paletteSelection: Binding<ThemeSelection> {
        Binding(
            get: { theme.paletteSelection ?? theme.selection },
            set: { theme.paletteSelection = $0 },
        )
    }
}

private struct AboutSettings: View {
    let checksForUpdates: Binding<Bool>?
    let showsWhatsNew: Binding<Bool>?
    let engine: (any EditingEngine)?
    private let info = Bundle.main.infoDictionary ?? [:]

    var body: some View {
        VStack(spacing: 6) {
            Image(nsImage: NSApp.applicationIconImage)
                .resizable()
                .frame(width: 112, height: 112)
                .padding(.bottom, 6)
            Text(info["CFBundleDisplayName"] as? String ?? "Redlamp")
                .font(.title2.weight(.semibold))
            Text(version)
                .foregroundStyle(.secondary)
                .textSelection(.enabled)
            if let checksForUpdates {
                Toggle(
                    String(
                        localized: "Automatically check for updates",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    ),
                    isOn: checksForUpdates,
                )
                .padding(.top, 4)
            }
            if let showsWhatsNew {
                Toggle(
                    String(
                        localized: "Show what's new after updates",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    ),
                    isOn: showsWhatsNew,
                )
            }
            Text(String(
                localized: "Redlamp develops your raw photos without ever touching the originals.",
                table: "Settings",
                bundle: RedlampLocalization.bundle,
            ))
            .multilineTextAlignment(.center)
            .padding(.top, 10)
            Link(
                String(localized: "Support Redlamp", table: "Settings", bundle: RedlampLocalization.bundle),
                destination: SettingsView.supportURL,
            )
            .padding(.top, 4)
            if let engine {
                Button(String(
                    localized: "Acknowledgements and Trademarks",
                    table: "Settings",
                    bundle: RedlampLocalization.bundle,
                )) { AcknowledgementsWindowController.show(engine: engine) }
                    .buttonStyle(.link)
            }
            if let copyright = info["NSHumanReadableCopyright"] as? String {
                Text(copyright)
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.top, 4)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 28)
        .padding(.horizontal, 32)
    }

    private var version: String {
        let short = info["CFBundleShortVersionString"] as? String ?? "–"
        let build = info["CFBundleVersion"] as? String
        return build.map { String(
            localized: "Version \(short) (\($0))",
            table: "Settings",
            bundle: RedlampLocalization.bundle,
        ) } ?? String(localized: "Version \(short)", table: "Settings", bundle: RedlampLocalization.bundle)
    }
}

extension Text {
    func formFooter() -> some View {
        font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
    }
}
