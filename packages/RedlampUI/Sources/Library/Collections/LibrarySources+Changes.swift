import Foundation
import RedlampLibrary

/// The Collections section's changes (LIB-23): sets and collections made, renamed, moved into a set and deleted,
/// the selection's photos put in a collection and taken out of the one shown, and the target collection chosen.
/// Each is one of the library's batches, on Library's Undo with the panels' and culling's changes, made off the
/// main thread; the list is counted again once it's made.
public extension LibrarySources {
    /// The place `name` names inside `set`, or at the top of the list; nil when the name is left empty.
    func place(named name: String, inside set: CollectionPath?) -> CollectionPath? {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return set.map { $0.appending(name) } ?? CollectionPath(names: [name])
    }

    /// Why `name` can't name a place inside `set`, in words; nil when it can. `renaming` is the place being
    /// renamed, which may keep its name.
    func problem(naming name: String, inside set: CollectionPath?, renaming: CollectionPath? = nil) -> String? {
        guard let path = place(named: name, inside: set) else { return String(
            localized: "Give it a name.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ) }
        guard path != renaming, collections[path] != nil else { return nil }
        return String(
            localized: "“\(path.displayName)” is in the collection list already.",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )
    }

    /// Makes a set, or a collection inside `set`; `adding` the selection's photos to a collection, and making it
    /// the target with `target`. One change with Undo; false when it can't be made.
    @discardableResult
    func create(
        _ kind: CollectionKind, named name: String, inside set: CollectionPath? = nil, adding: Bool = false,
        target: Bool = false,
    ) -> Bool {
        guard let model, problem(naming: name, inside: set) == nil, let path = place(named: name, inside: set) else {
            return false
        }
        var changes: [PanelChange] = [.collections(.create(path, kind))]
        if target, kind == .collection {
            changes.append(.collections(.target(path)))
        }
        let title = "New \(kind == .set ? "collection set" : "collection") “\(path.displayName)”"
        let displayTitle = kind == .set
            ? String(
                localized: "New collection set “\(path.displayName)”",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(
                localized: "New collection “\(path.displayName)”",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
        guard adding, kind == .collection, model.selectedCount > 0 else { return make(
            changes,
            title: title,
            displayTitle: displayTitle,
        ) }
        let photos = selectedPhotosNow()
        Task { [weak self] in
            guard let self else { return }
            let ids = await photos()
            make(
                ids.isEmpty ? changes : changes + [.collections(.add(ids, to: path))],
                title: title,
                displayTitle: displayTitle,
                onSelection: true,
            )
        }
        return true
    }

    /// Makes a smart collection of the photos `query` finds, named `name` inside `set`; with `editing`, gives the
    /// smart collection at that path the query, the name and the set. One change with Undo.
    @discardableResult
    func saveSmart(_ query: String, named name: String, inside set: CollectionPath?, editing: CollectionPath? = nil)
        -> Bool {
        guard problem(naming: name, inside: set, renaming: editing) == nil, let path = place(named: name, inside: set)
        else { return false }
        var changes: [PanelChange] = []
        if let editing, editing != path {
            changes.append(.collections(.rename(editing, to: path)))
        }
        changes.append(.collections(.smart(path, query: query)))
        let title = editing == nil ? "New smart collection “\(path.displayName)”" : "Edit “\(path.displayName)”"
        let displayTitle = editing == nil
            ? String(
                localized: "New smart collection “\(path.displayName)”",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
            : String(localized: "Edit “\(path.displayName)”", table: "LibraryUI", bundle: RedlampLocalization.bundle)
        let reshow = editing.map { shown == .collection($0) && $0 != path } ?? false
        return make(changes, title: title, displayTitle: displayTitle) { [weak self] in
            if reshow {
                self?.show(.collection(path))
            }
        }
    }

    /// Renames the set or collection at `path` within its set, everything inside it following; the source shown
    /// within it is shown again under its new name.
    @discardableResult
    func rename(_ path: CollectionPath, to name: String) -> Bool {
        guard problem(naming: name, inside: path.parent, renaming: path) == nil,
              let renamed = place(named: name, inside: path.parent), renamed != path
        else { return false }
        return move(
            path,
            to: renamed,
            title: "Rename “\(path.displayName)” to “\(renamed.name)”",
            displayTitle: String(
                localized: "Rename “\(path.displayName)” to “\(renamed.name)”",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
        )
    }

    /// Moves the place at `path` into `set`, or to the top of the list.
    @discardableResult
    func move(_ path: CollectionPath, into set: CollectionPath?) -> Bool {
        guard set != path.parent, !(set?.isWithin(path) ?? false), let moved = place(named: path.name, inside: set),
              collections[moved] == nil
        else { return false }
        return move(
            path,
            to: moved,
            title: "Move “\(path.displayName)” to “\(set?.displayName ?? "Collections")”",
            displayTitle: String(
                localized: "Move “\(path.displayName)” to “\(set?.displayName ?? String(localized: "Collections", table: "LibraryUI", bundle: RedlampLocalization.bundle))”",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
        )
    }

    private func move(_ path: CollectionPath, to moved: CollectionPath, title: String, displayTitle: String) -> Bool {
        let shown = if case let .collection(within)? = shown,
                       within.isWithin(path) {
            within
        } else {
            CollectionPath?.none
        }
        return make([.collections(.rename(path, to: moved))], title: title, displayTitle: displayTitle) { [weak self] in
            if let shown {
                self?.show(.collection(shown.replacingPrefix(path, with: moved)))
            }
        }
    }

    /// Takes the place at `path` and everything inside it out of the list and off every photo; All Photographs
    /// takes the place of the source shown within it.
    @discardableResult
    func delete(_ path: CollectionPath) -> Bool {
        let shownWithin = if case let .collection(within)? = shown {
            within.isWithin(path)
        } else {
            false
        }
        return make(
            [.collections(.delete([path]))],
            title: "Delete “\(path.displayName)”",
            displayTitle: String(
                localized: "Delete “\(path.displayName)”",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ),
        ) { [weak self] in
            if shownWithin {
                self?.show(.allPhotographs)
            }
        }
    }

    /// Makes the collection at `path` the target, which Add to Target Collection puts photos in; nil makes it the
    /// quick collection, Marked.
    @discardableResult
    func setTarget(_ path: CollectionPath?) -> Bool {
        guard path != target else { return false }
        return make(
            [.collections(.target(path))],
            title: path.map { "Make “\($0.displayName)” the target" } ?? "Make Marked the target",
            displayTitle: path.map { String(
                localized: "Make “\($0.displayName)” the target",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) } ?? String(localized: "Make Marked the target", table: "LibraryUI", bundle: RedlampLocalization.bundle),
        )
    }

    /// Whether the selection's photos can go in a collection now: there's a collection, and photos selected that
    /// aren't in the Trash or missing.
    var canAdd: Bool {
        guard let model, model.library.service?.isReady == true, model.selection != nil else { return false }
        return !model.library.showsRecentlyTrashed && !model.showsMissingPhotos
    }

    /// The index's IDs of the photos selected now, found when they're asked for: a source's are their own IDs,
    /// whose rows needn't be read; a folder's own list finds them by address, a version's row for a version (LIB-48).
    private func selectedPhotosNow() -> @MainActor () async -> [Int64] {
        guard let model else { return { [] } }
        if model.library.showsIndexIDs {
            let ids = model.selectedIDs
            return { ids }
        }
        let photos = model.selectedAddresses
        return { [weak self] in await self?.indexIDs(of: photos) ?? [] }
    }

    /// Puts the selection's photos in the collection at `path`.
    @discardableResult
    func add(to path: CollectionPath) -> Bool {
        guard canAdd, collections[path].map({ $0.kind == .collection }) ?? true else { return false }
        let photos = selectedPhotosNow()
        Task { [weak self] in
            guard let self else { return }
            let ids = await photos()
            guard !ids.isEmpty else { return }
            make(
                [.collections(.add(ids, to: path))], title: "Add \(Self.count(ids.count)) to “\(path.displayName)”",
                displayTitle: String(
                    localized: "Add \(LibraryPanels.localizedCount(ids.count)) to “\(path.displayName)”",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ),
                onSelection: true,
            )
        }
        return true
    }

    /// Puts the selection's photos in the target collection, or marks them while Marked is the target.
    @discardableResult
    func addToTarget() -> Bool {
        guard canAdd, let model else { return false }
        guard let target else { return model.cull(.mark(true)) }
        return add(to: target)
    }

    /// The collection shown that photos can be taken out of: not a set or a smart collection.
    var collectionShown: CollectionPath? {
        guard case let .collection(path)? = shown, collections[path]?.kind == .collection else { return nil }
        return path
    }

    /// Whether Remove from Collection would take photos out of the collection shown, or out of Marked.
    var canRemove: Bool {
        (collectionShown != nil || shown == .marked) && model?.selection != nil
    }

    /// Takes the selection's photos out of the collection shown; in Marked, Redlamp's quick collection, takes their
    /// mark off, as Lightroom Classic's Delete takes a photo out of its Quick Collection (LIB-46).
    @discardableResult
    func removeFromShown() -> Bool {
        if shown == .marked, let model {
            return model.cull(.mark(false))
        }
        guard let path = collectionShown else { return false }
        let photos = selectedPhotosNow()
        Task { [weak self] in
            guard let self else { return }
            let ids = await photos()
            guard !ids.isEmpty else { return }
            make(
                [.collections(.remove(ids, from: path))],
                title: "Remove \(Self.count(ids.count)) from “\(path.displayName)”", displayTitle: String(
                    localized: "Remove \(LibraryPanels.localizedCount(ids.count)) from “\(path.displayName)”",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ), onSelection: true,
            )
        }
        return true
    }

    /// The places photos can be put in: every collection, by its name in the list.
    var collectionsTakingPhotos: [CollectionPath] {
        _ = rows
        return collections.values.filter { $0.kind == .collection }.map(\.path)
            .sorted { $0.displayName.localizedStandardCompare($1.displayName) == .orderedAscending }
    }
}

extension LibrarySources {
    /// Makes `changes` as one step of Library's Undo, then counts again and runs `then`.
    @discardableResult
    func make(
        _ changes: [PanelChange], title: String, displayTitle: String? = nil, onSelection: Bool = false,
        then: (@MainActor () -> Void)? = nil,
    ) -> Bool {
        guard let model else { return false }
        let panels = model.libraryPanels
        guard panels.make(changes, title: title, displayTitle: displayTitle, onSelection: onSelection)
        else { return false }
        Task { [weak self] in
            await panels.written()
            self?.recount()
            then?()
        }
        return true
    }

    /// `12 photos`, `a photo`.
    static func count(_ photos: Int) -> String {
        LibraryPanels.count(photos)
    }
}
