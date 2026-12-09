@_spi(Harness) import RedlampUI
import SwiftUI

/// The menu bar, built from `ShortcutAction` so menus, keys and the ⌘/ sheet always agree, with the keys as
/// Settings › Shortcuts has them (LIB-36). Items are enabled when `canPerform` says so, as the command palette dims
/// its rows. What they show is read from `menu` and the keymap alone, never from the model: SwiftUI makes the whole
/// main menu again whenever anything read here changes.
struct AppCommands: Commands {
    let model: EditorModel
    let menu: MenuBarState
    let updates: Updates?
    let onWelcome: () -> Void
    let onWhatsNew: () -> Void
    let onOpen: () -> Void
    let onExport: () -> Void
    let onExportWithPrevious: () -> Void
    @Environment(\.openWindow) private var openWindow
    @Environment(\.openURL) private var openURL

    var body: some Commands {
        #if DEBUG || REDLAMP_PROFILING
            let started = MenuBarProbe.shared.rebuilding()
            defer { MenuBarProbe.shared.built(since: started) }
        #endif
        return menus
    }

    /// In parts, each type-checked on its own: as one body, the menus come near the Debug build's limit for a body on
    /// CI's slower Mac.
    @CommandsBuilder private var menus: some Commands {
        appAndFileMenus
        editMenu
        CommandMenu(String(localized: "Library", table: "Shell", bundle: RedlampLocalization.bundle)) { libraryItems }
        CommandMenu(String(localized: "Photo", table: "Shell", bundle: RedlampLocalization.bundle)) {
            photoFileItems
            Divider()
            photoSettingsItems
            Divider()
            photoStackAndSelectionItems
            Divider()
            photoMarkingItems
        }
        viewMenu
        windowAndHelpMenus
    }

    @CommandsBuilder private var appAndFileMenus: some Commands {
        CommandGroup(after: .appInfo) {
            if let updates {
                Button(String(localized: "Check for Updates…", table: "Shell", bundle: RedlampLocalization.bundle)) {
                    updates.check()
                }
                .disabled(!updates.canCheck)
            }
        }

        CommandGroup(replacing: .newItem) {
            item(.openFolder, perform: onOpen)
            item(.importPhotos)
            item(.importFromLightroom)
            item(.importFromApplePhotos)
            item(.importKeywords)
            item(.exportKeywords)
            Divider()
            item(.newCollection)
            item(.newSmartCollection)
            item(.newCollectionSet)
            Divider()
            item(.export, perform: onExport)
            item(.exportWithPrevious, perform: onExportWithPrevious)
        }
    }

    @CommandsBuilder private var editMenu: some Commands {
        CommandGroup(replacing: .undoRedo) {
            item(.undo)
            item(.redo)
        }

        // Ahead of the Photo menu's Auto Sync (⇧⌥⌘A): key presses made as the regression driver makes them reach an
        // earlier item with the key and ⇧ (`MenuBarCollisions`).
        CommandGroup(after: .pasteboard) {
            Divider()
            item(.selectAllPhotos)
            item(.deselectOtherPhotos)
        }

        // Edit ▸ Find: the command palette, and ⌘F for its sliders.
        CommandGroup(replacing: .textEditing) {
            item(.commandPalette)
            item(.findAdjustment)
        }
    }

    @ViewBuilder private var libraryItems: some View {
        item(.renamePhotos)
        toggle(.keywordPainter)
        Divider()
        item(.convertLightroomEdits)
        Divider()
        // For the folder added to Folders that holds the folder open (LIB-11).
        item(.moveEditsAndMetadata)
        Divider()
        // For the Library Health check shown (LIB-40).
        item(.acceptHealthProposals)
    }

    /// The photos' files, Library Health's decisions and the collections.
    @ViewBuilder private var photoFileItems: some View {
        // Ahead of Reset All Settings (⇧⌘R): AppKit gives ⌘R to the first item whose key is R.
        item(.showInFinder)
        item(.putBack)
        item(.putBackBatch)
        item(.keepAnyway)
        item(.listAgain)
        item(.locateMissingPhoto)
        item(.removeMissingPhotos)
        // The Library menu's item, ahead of this one, carries the key.
        item(.renamePhotos, keyed: false)
        item(.moveToFolder)
        item(.copyToFolder)
        item(.downloadOriginals)
        item(.moveToTrash)
        Divider()
        item(.addToCollection)
        item(.addToTargetCollection)
        item(.removeFromCollection)
    }

    /// The edit's settings, auto settings, rotation, snapshots and copies.
    @ViewBuilder private var photoSettingsItems: some View {
        item(.copySettings)
        item(.copySettingsAgain)
        item(.pasteSettings)
        item(.pastePrevious)
        item(.syncSettings)
        item(.syncSettingsAgain)
        item(.undoSync)
        toggle(.toggleAutoSync)
        Divider()
        item(.autoTone)
        item(.autoWhiteBalance)
        item(.calibrateFromTarget)
        item(.resetAll)
        Divider()
        item(.rotateLeft)
        item(.rotateRight)
        Divider()
        item(.newSnapshot)
        item(.newPreset)
        item(.createVersion)
        versionItems
    }

    /// The open photo's edits, its own and its versions, to open, and the version open to rename or remove (EDT-09);
    /// in Library, the active photo renamed when it's a version (LIB-48).
    @ViewBuilder private var versionItems: some View {
        let shown = menu.shown
        Menu(String(localized: "Versions", table: "Shell", bundle: RedlampLocalization.bundle)) {
            if shown.canOpenVersions {
                Toggle(String(localized: "Original", table: "Shell", bundle: RedlampLocalization.bundle), isOn: Binding(
                    get: { menu.shown.openVersion == nil },
                    set: {
                        if $0 {
                            model.showVersion(nil)
                        }
                    },
                ))
                ForEach(shown.versions) { version in
                    Toggle(version.name, isOn: Binding(
                        get: { menu.shown.openVersion == version.id },
                        set: {
                            if $0 {
                                model.showVersion(version.id)
                            }
                        },
                    ))
                }
                Divider()
            }
            Button(String(localized: "Rename Version…", table: "Shell", bundle: RedlampLocalization.bundle)) {
                model.chooseVersionName()
            }
            .disabled(!shown.canRenameVersion)
            Button(String(localized: "Remove Version…", table: "Shell", bundle: RedlampLocalization.bundle)) {
                if let open = menu.shown.openVersion {
                    model.confirmRemovingVersion(open)
                }
            }
            .disabled(shown.openVersion == nil || !shown.canChangeVersions)
        }
        .disabled(!shown.canOpenVersions && !shown.canRenameVersion)
    }

    /// Focus stacks, stacks, and moving through the photos.
    @ViewBuilder private var photoStackAndSelectionItems: some View {
        let shown = menu.shown
        item(.mergeFocusStack)
        item(.editFocusStack)
        // Lightroom Classic's Photo ▸ Stacking (LIB-28).
        Menu(String(localized: "Stacking", table: "Shell", bundle: RedlampLocalization.bundle)) {
            item(.stackPhotos)
            item(.unstackPhotos)
            item(.removeFromStack)
            item(.splitStack)
            Divider()
            item(.moveToStackTop)
            item(.moveUpInStack)
            item(.moveDownInStack)
            Divider()
            item(.toggleStack)
            item(.openAllStacks)
            item(.closeAllStacks)
        }
        .disabled(shown.isModalDialogOpen)
        Divider()
        item(.previousPhoto)
        item(.nextPhoto)
        item(.firstPhoto)
        item(.lastPhoto)
        item(.previousGroup)
        item(.nextGroup)
    }

    /// Ratings, flags, labels, the mark and keywords: in Library on the whole selection, in Develop on the active
    /// photo (LIB-15).
    @ViewBuilder private var photoMarkingItems: some View {
        let shown = menu.shown
        Menu(String(localized: "Set Rating", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach([ShortcutAction.rating0, .rating1, .rating2, .rating3, .rating4, .rating5]) { item($0) }
            Divider()
            item(.decreaseRating)
            item(.increaseRating)
        }
        Menu(String(localized: "Set Flag", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach([ShortcutAction.flagPick, .flagReject, .unflag]) { item($0) }
        }
        Menu(String(localized: "Set Color Label", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach([ShortcutAction.labelRed, .labelYellow, .labelGreen, .labelBlue]) { item($0) }
            item(.labelPurple)
            if !shown.customLabels.isEmpty {
                Divider()
                ForEach(shown.customLabels, id: \.self) { name in
                    Button { model.setCustomLabel(name) } label: {
                        Label { Text(name) } icon: {
                            Image(nsImage: MenuBarState.swatch(ofCustomLabel: name, in: shown))
                        }
                    }
                    .disabled(!menu.isEnabled(.clearLabel))
                }
            }
            Divider()
            item(.clearLabel)
            Button(String(localized: "Custom Labels…", table: "Shell", bundle: RedlampLocalization.bundle)) {
                model.showCustomLabels()
            }
            .disabled(shown.module != .library || shown.isModalDialogOpen)
        }
        item(.toggleMark)
        keywordSetMenu
        item(.editCaptureTime)
        toggle(
            .autoAdvance,
            titled: String(
                localized: "Auto Advance in \(RedlampLocalization.shellTitle(menu.shown.autoAdvancePlace.title))",
                table: "Shell",
                bundle: RedlampLocalization.bundle,
            ),
        )
    }

    /// Library's keyword set (LIB-21): its nine keywords on the selection, toggled, and the set chosen.
    private var keywordSetMenu: some View {
        let shown = menu.shown
        return Menu(String(localized: "Keyword Set", table: "Shell", bundle: RedlampLocalization.bundle)) {
            Picker(
                String(localized: "Keyword Set", table: "Shell", bundle: RedlampLocalization.bundle),
                selection: Binding(
                    get: { menu.shown.activeKeywordSet },
                    set: { model.libraryPanels.chooseKeywordSet($0) },
                ),
            ) {
                ForEach(shown.keywordSets) { Text($0.name).tag($0.name) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            .disabled(shown.module != .library || shown.isModalDialogOpen)
            Divider()
            ForEach(ShortcutAction.allCases.filter { $0.keywordSetNumber != nil }) { action in
                item(action, titled: action.keywordSetNumber.flatMap { shown.keywords[$0 - 1] })
            }
        }
    }

    @CommandsBuilder private var viewMenu: some Commands {
        CommandGroup(before: .toolbar) {
            viewLibraryItems
            Divider()
            viewFilterItems
        }

        CommandGroup(after: .toolbar) {
            viewPhotoItems
        }
    }

    /// The modules, Library's views, its grid's styles and groups, and the thumbnails' size.
    @ViewBuilder private var viewLibraryItems: some View {
        let shown = menu.shown
        item(.libraryModule)
        item(.developModule)
        item(.previousModule)
        Divider()
        ForEach([ShortcutAction.gridView, .loupeView, .compareView, .surveyView, .swapCompared, .makeSelect]) {
            item($0)
        }
        Divider()
        Menu(String(localized: "Grid View Style", table: "Shell", bundle: RedlampLocalization.bundle)) {
            Picker(
                String(localized: "Grid View Style", table: "Shell", bundle: RedlampLocalization.bundle),
                selection: Binding(
                    get: { menu.shown.cellStyle },
                    set: { model.setCellStyle($0) },
                ),
            ) {
                ForEach(GridCellStyle.allCases, id: \.self) { Text(RedlampLocalization.shellTitle($0.title)).tag($0) }
            }
            .pickerStyle(.inline)
            .labelsHidden()
            .disabled(shown.module != .library || shown.isModalDialogOpen)
            Divider()
            item(.cycleGridStyle)
        }
        Menu(String(localized: "Group By", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach(ShortcutAction.allCases.filter { $0.groupKey != nil }) { toggle($0) }
            Divider()
            item(.tighterMoments)
            item(.looserMoments)
            toggle(.unpickedMoments)
            Divider()
            item(.toggleGroup)
            item(.openAllGroups)
            item(.closeAllGroups)
        }
        item(.largerThumbnails)
        item(.smallerThumbnails)
    }

    /// The filter bar, its presets and the sort.
    @ViewBuilder private var viewFilterItems: some View {
        let shown = menu.shown
        item(.toggleFilterBar)
        toggle(.toggleFilters)
        toggle(.lockFilters)
        Menu(String(localized: "Filter Presets", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach(shown.filterPresets) { preset in
                Toggle(preset.localizedName, isOn: Binding(
                    get: { menu.shown.filterPreset == preset },
                    set: { _ in model.libraryFilters?.choose(preset) },
                ))
            }
        }
        .disabled(!shown.hasFilters || shown.isModalDialogOpen)
        Menu(String(localized: "Sort", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach(ShortcutAction.allCases.filter { $0.sortField != nil }) { toggle($0) }
            Divider()
            item(.reverseSort)
        }
        Divider()
    }

    /// Before and after, the zoom, the panels, the sources shown and the filmstrip.
    @ViewBuilder private var viewPhotoItems: some View {
        let shown = menu.shown
        Menu(String(localized: "Before / After", table: "Shell", bundle: RedlampLocalization.bundle)) {
            item(.beforeAfter)
            Divider()
            Picker(String(localized: "Layout", table: "Shell", bundle: RedlampLocalization.bundle), selection: Binding(
                get: { menu.shown.compareLayout },
                set: { model.showComparison(in: $0) },
            )) {
                ForEach(CompareLayout.allCases) { Text(RedlampLocalization.shellTitle($0.title)).tag($0) }
            }
            .pickerStyle(.inline)
            .disabled(!shown.hasSelection || shown.isModalDialogOpen)
            Divider()
            item(.nextCompareLayout)
            item(.previousCompareLayout)
        }
        item(.zoomIn)
        item(.zoomOut)
        toggle(.labReadout)
        commandItem(.toggleRightPanel)
        toggle(.showPhotosInSubfolders)
        item(.showRecentlyTrashed)
        // The Library panel's entries (LIB-23).
        ForEach([ShortcutAction.showAllPhotographs, .showPreviousImport, .showMarked, .showRejected]) { item($0) }
        Menu(String(localized: "Develop Panels", table: "Shell", bundle: RedlampLocalization.bundle)) {
            ForEach(Self.developPanels) { item($0) }
        }
        Menu(String(localized: "Filmstrip", table: "Shell", bundle: RedlampLocalization.bundle)) {
            item(.toggleFilmstrip)
            Toggle(
                String(localized: "Hide Automatically", table: "Shell", bundle: RedlampLocalization.bundle),
                isOn: Binding(
                    get: { menu.shown.filmstripHidesAutomatically },
                    set: { model.filmstripHidesAutomatically = $0 },
                ),
            )
            .disabled(shown.isModalDialogOpen)
            Toggle(
                String(localized: "Show Info Line", table: "Shell", bundle: RedlampLocalization.bundle),
                isOn: Binding(
                    get: { menu.shown.filmstripShowsInfoLine },
                    set: { model.filmstripShowsInfoLine = $0 },
                ),
            )
            .disabled(shown.isModalDialogOpen)
            Divider()
            ForEach(FilmstripSize.allCases, id: \.self) { size in
                Toggle(RedlampLocalization.shellTitle(size.title), isOn: Binding(
                    get: { menu.shown.filmstripSize == size },
                    set: {
                        if $0 {
                            model.filmstripSize = size
                        }
                    },
                ))
                .disabled(shown.isModalDialogOpen)
            }
        }
        Menu(String(localized: "Background Color", table: "Shell", bundle: RedlampLocalization.bundle)) {
            item(.cycleDevelopBackground)
            item(.cycleDevelopBackgroundBack)
            Divider()
            ForEach(DevelopBackground.allCases, id: \.self) { background in
                Toggle(RedlampLocalization.shellTitle(background.title), isOn: Binding(
                    get: { menu.shown.developBackground == background },
                    set: { isOn in
                        if isOn {
                            model.developBackground = background
                        }
                    },
                ))
                .disabled(shown.isModalDialogOpen || shown.module != .develop)
            }
        }
        Divider()
    }

    @CommandsBuilder private var windowAndHelpMenus: some Commands {
        let shown = menu.shown
        CommandGroup(before: .windowList) {
            item(.filmLooks) { openWindow(id: FilmCatalogView.windowID) }
            Divider()
        }

        CommandGroup(after: .help) {
            Button(
                String(localized: "Welcome to Redlamp", table: "Shell", bundle: RedlampLocalization.bundle),
                action: onWelcome,
            )
            Button(WhatsNewWindowController.title, action: onWhatsNew)
            item(.sendFeedback)
            Button(String(localized: "Your Reports…", table: "Shell", bundle: RedlampLocalization.bundle)) {
                FeedbackActions.presentReports(model: model)
            }
            .disabled(shown.isModalDialogOpen)
            item(.showShortcuts)
            item(.testCamera)
            Divider()
            Button(AcknowledgementsWindowController.menuTitle) {
                AcknowledgementsWindowController.show(engine: model.engine)
            }
            Button(String(localized: "Support Redlamp", table: "Shell", bundle: RedlampLocalization.bundle)) {
                openURL(SettingsView.supportURL)
            }
        }
    }

    static let developPanels: [ShortcutAction] = [
        .panelBasic, .panelToneCurve, .panelColorMixer, .panelColorGrading, .panelDetail, .panelLens, .panelTransform,
        .panelEffects, .panelCalibration,
    ]

    /// A menu item for `action`, titled `title` if given. Its first key, if it has ⌘, is the item's key
    /// equivalent unless it isn't `keyed`; a key without ⌘ is shown in the title, because a modifier-free key
    /// equivalent would also fire while typing in a text field.
    private func item(
        _ action: ShortcutAction, titled title: String? = nil, keyed: Bool = true, perform: (() -> Void)? = nil,
    ) -> some View {
        Button(self.title(of: action, titled: title)) {
            if let perform {
                perform()
            } else {
                model.perform(action)
            }
        }
        .keyboardShortcut(keyed ? keyEquivalent(of: action) : nil)
        .disabled(!action.isAvailable || !menu.isEnabled(action))
    }

    /// A menu item carrying the first of the action's keys with ⌘, which menus can: an action whose first
    /// key is a single key, as F8 for the right panel is, and which has a ⌘ key besides.
    private func commandItem(_ action: ShortcutAction) -> some View {
        Button(action.title) { model.perform(action) }
            .keyboardShortcut(action.combos.first(where: \.command)?.keyboardShortcut)
            .disabled(!menu.isEnabled(action))
    }

    /// A menu item with a checkmark while its action is on, and its key as `item`'s.
    private func toggle(_ action: ShortcutAction, titled title: String? = nil) -> some View {
        let isOn = menu.isChecked(action)
        return Toggle(
            self.title(of: action, titled: title),
            isOn: Binding(get: { isOn }, set: { _ in model.perform(action) }),
        )
        .keyboardShortcut(keyEquivalent(of: action))
        .disabled(!menu.isEnabled(action))
    }

    /// The item's key equivalent: the action's first key, if it has ⌘ and isn't another action's in the module
    /// shown, as ⌘N is New Collection's in Library and New Snapshot's in Develop, nor another's that takes the key
    /// they share now, as ⌘⌫ is Put Back's in Recently Trashed and Move to Trash's elsewhere. AppKit gives a key to
    /// the first item that has it, enabled or not.
    private func keyEquivalent(of action: ShortcutAction) -> KeyboardShortcut? {
        let keymap = ShortcutKeymap.current
        guard keymap.menuCarriesKey(of: action, in: menu.shown.module, claimed: menu.shown.claimed) else { return nil }
        return keymap.combos(for: action).first?.keyboardShortcut
    }

    private func title(of action: ShortcutAction, titled title: String? = nil) -> String {
        let title = title ?? action.plannedPhase.map { "\(action.title) (\($0))" } ?? action.title
        guard let key = action.combos.first, !key.command else { return title }
        return "\(title)    \(key.display)"
    }
}
