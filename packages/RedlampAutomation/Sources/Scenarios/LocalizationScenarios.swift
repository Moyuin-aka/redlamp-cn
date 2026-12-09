#if DEBUG || REDLAMP_PROFILING
    import AppKit
    import Foundation
    import RedlampEngineAPI
    @_spi(Harness) import RedlampUI

    enum LocalizationScenarios {
        static let all: [Scenario] = [simplifiedChinese]

        static let simplifiedChinese = Scenario(
            "localization.zh-hans",
            "Simplified Chinese resources, menu dispatch and committed Chinese/English palette searches",
            tiers: [.smoke, .full], claims: [.feature("workspace.palette")], needsFocus: true,
        ) { app in
            let language = try app.main { _ in UserDefaults.standard.stringArray(forKey: "AppleLanguages")?.first }
            guard language == "zh-Hans" else {
                throw ScenarioSkip("Run with --language zh-Hans to exercise Simplified Chinese")
            }
            let resources = try app.main { _ -> Bool in
                let bundle = RedlampLocalization.bundle
                let title = ShortcutAction.commandPalette.title
                return bundle.path(
                    forResource: "Palette",
                    ofType: "strings",
                    inDirectory: nil,
                    forLocalization: "zh-Hans",
                ) != nil
                    && title != ShortcutAction.commandPalette.englishTitle
                    && title.unicodeScalars.contains { (0x4E00 ... 0x9FFF).contains($0.value) }
            }
            try app.expect(resources, "Simplified Chinese resources were not selected from the UI bundle")
            try app.open("Bitmap.jpg")
            try app.main { $0.showModule(.develop) }
            try LeftSideShotsScenarios.shoot(app, "zh-hans-develop")
            defer {
                try? app.main { model in
                    for _ in 0 ..< 3 {
                        _ = model.commandPalette?.handle(.escape)
                    }
                }
            }

            // Choose the actual menu item using the same localized action producer as menu routing.
            try app.choose(.commandPalette, expectPerformed: false)
            try app.wait("the localized palette field") { model in
                guard model.commandPalette != nil, let window = Views.editorWindow else { return false }
                return Views.find("palette.field", in: window) != nil && window.firstResponder is NSTextView
            }
            try insertCommitted("曝光", app: app)
            try app.wait("Chinese exposure search") { model in
                model.commandPalette?.text == "曝光" && model.commandPalette?.rows.first?.kind == .slider(.exposure)
            }
            try LeftSideShotsScenarios.shoot(app, "zh-hans-palette")
            let title = try app.main { $0.commandPalette?.rows.first?.title }
            try app.expect(
                title == ParameterID.exposure.localizedDisplayName && title != ParameterID.exposure.displayName,
                "The exposure result didn't display its Chinese parameter label",
            )
            try app.pressInWindow(KeyCombo(.character("\r")))
            try app.wait("the exposure slider opened by Return") { model in
                guard let palette = model.commandPalette else { return false }
                if case let .slider(parameter, _) = palette.level {
                    return parameter == .exposure
                }
                return false
            }
            try LeftSideShotsScenarios.shoot(app, "zh-hans-exposure")
            try app.pressInWindow(KeyCombo(.escape))
            try app.pressInWindow(KeyCombo(.escape))
            try app.wait("the palette to close") { $0.commandPalette == nil }

            try app.press(.commandPalette, expectPerformed: false)
            try app.wait("the palette to reopen") { $0.commandPalette != nil }
            try insertCommitted("exposure", app: app)
            try app.wait("the retained English exposure alias") { model in
                model.commandPalette?.text == "exposure" && model.commandPalette?.rows.first?.kind == .slider(.exposure)
            }
            try insertCommitted("color mixer orange", app: app)
            try app.wait("the retained English panel context and color band") { model in
                model.commandPalette?.text == "color mixer orange"
                    && model.commandPalette?.rows.contains { $0.kind == .slider(ColorBand.orange.hueParameter) } == true
            }
            try app.pressInWindow(KeyCombo(.escape))
            try app.wait("the English alias search to close") { $0.commandPalette == nil }
            app.covered(.feature("workspace.palette"), via: .menu)
            app.covered(.feature("workspace.palette"), via: .key)
        }

        /// The field editor's committed-text input path, also used when an input method commits a candidate.
        private static func insertCommitted(_ text: String, app: RunningApp) throws {
            try app.main { _ in
                guard let window = Views.editorWindow,
                      Views.find("palette.field", in: window) != nil,
                      let editor = window.firstResponder as? NSTextView
                else { throw ScenarioFailure("The palette's field editor isn't focused") }
                editor.selectAll(nil)
                editor.insertText(text, replacementRange: editor.selectedRange())
            }
        }
    }
#endif
