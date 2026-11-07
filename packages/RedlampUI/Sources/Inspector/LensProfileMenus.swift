import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// Lightroom's Setup menu for lens profiles (LNS-15): Default and Auto match a profile to the
/// photo's lens; Custom keeps the one chosen in the menus below.
struct LensProfileSetupPicker: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        Picker(String(localized: "Setup", table: "Develop", bundle: RedlampLocalization.bundle), selection: Binding(
            get: { model.lensProfileSetup },
            set: { model.setLensProfileSetup($0) },
        )) {
            ForEach(LensProfileChoice.Setup.allCases, id: \.self) { Text(developText($0.name)).tag($0) }
        }
        .labelsHidden()
        .controlSize(.small)
        .disabled(model.info?.isRaw != true)
        .help(String(
            localized: "Default and Auto use the lens profile matched to the photo's lens; Custom, the one chosen below",
            table: "Develop",
            bundle: RedlampLocalization.bundle,
        ))
    }
}

/// Lightroom's Make, Model and Profile menus (LNS-15), over the lens profiles on this Mac the photo
/// can use. Choosing in any of them chooses a profile, and makes the Setup Custom.
struct LensProfilePicker: View {
    enum Level {
        case make, model, profile
    }

    @Environment(EditorModel.self) private var model
    let level: Level

    /// "" stands for no profile.
    static func items(_ level: Level, in model: EditorModel) -> [(tag: String, title: String)] {
        let options = model.lensProfileOptions ?? []
        let shown = model.shownLensProfile
        func unique(_ names: [String]) -> [(tag: String, title: String)] {
            var seen = Set<String>()
            return names.filter { seen.insert($0).inserted }.map { ($0, $0) }
        }
        let items: [(tag: String, title: String)] = switch level {
        case .make: unique(options.map(\.make))
        case .model: unique(options.filter { $0.make == shown?.make }.map(\.model))
        case .profile:
            options.filter { $0.make == shown?.make && $0.model == shown?.model }.map { option in
                let sameName = options.filter { $0.name == option.name && $0.model == option.model }.count > 1
                return (option.fileName, option.name + (sameName ? " (\(option.folder.localizedShortName))" : ""))
            }
        }
        return shown == nil ? [("", developText("None"))] + items : items
    }

    static func selection(_ level: Level, in model: EditorModel) -> String {
        guard let shown = model.shownLensProfile else { return "" }
        return switch level {
        case .make: shown.make
        case .model: shown.model
        case .profile: shown.fileName
        }
    }

    var body: some View {
        let items = Self.items(level, in: model)
        Picker(Self.label(level), selection: Binding(
            get: { Self.selection(level, in: model) },
            set: { choose($0) },
        )) {
            ForEach(items, id: \.tag) { Text($0.title).tag($0.tag) }
        }
        .labelsHidden()
        .controlSize(.small)
        .disabled(model.info?.isRaw != true || (model.lensProfileOptions ?? []).isEmpty)
        .help(Self.help(level, in: model))
    }

    private func choose(_ tag: String) {
        guard !tag.isEmpty, tag != Self.selection(level, in: model) else { return }
        switch level {
        case .make: model.chooseLensProfile(make: tag)
        case .model: model.chooseLensProfile(make: model.shownLensProfile?.make ?? "", model: tag)
        case .profile:
            if let option = model.lensProfileOptions?.first(where: { $0.fileName == tag }) {
                model.chooseLensProfile(option)
            }
        }
    }

    static func label(_ level: Level) -> String {
        switch level {
        case .make: developText("Make")
        case .model: developText("Model")
        case .profile: developText("Profile")
        }
    }

    static func help(_ level: Level, in model: EditorModel) -> String {
        guard !(model.lensProfileOptions ?? []).isEmpty else {
            return String(
                localized: "No lens profile on this Mac fits this photo. Put LCP files in your Lens Profiles folder, or install Lightroom Classic or Camera Raw",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
        return switch level {
        case .make: String(localized: "The lens's maker", table: "Develop", bundle: RedlampLocalization.bundle)
        case .model: String(localized: "The lens", table: "Develop", bundle: RedlampLocalization.bundle)
        case .profile: model.shownLensProfile.map { String(
                localized: "\($0.fileName), in \($0.folder.localizedName)",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ) } ?? String(localized: "The lens profile", table: "Develop", bundle: RedlampLocalization.bundle)
        }
    }
}

extension LensProfileFolder {
    var localizedName: String {
        switch self {
        case .redlamp: String(
                localized: "your Lens Profiles folder",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .cameraRawUser: String(
                localized: "your Camera Raw lens profiles",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .cameraRaw: String(
                localized: "Camera Raw's lens profiles",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    var localizedShortName: String {
        switch self {
        case .cameraRawUser: String(localized: "your Camera Raw", table: "Develop", bundle: RedlampLocalization.bundle)
        case .redlamp, .cameraRaw: shortName
        }
    }
}

extension LensCorrection.Source {
    var localizedName: String {
        switch self {
        case .measured: String(localized: "Measured", table: "Develop", bundle: RedlampLocalization.bundle)
        case .profile: String(localized: "lens profile", table: "Develop", bundle: RedlampLocalization.bundle)
        case .dng, .sony, .fujifilm, .panasonic, .omSystem: name
        }
    }
}
