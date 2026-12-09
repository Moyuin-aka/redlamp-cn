import AppKit
import RedlampDesign
import RedlampEngineAPI

extension EditorModel: ParameterEditing {}

extension PanelSectionView {
    /// A Develop panel bound to the editor, as a card: expanded state, the Edited chip, the eye
    /// that turns it off and on, reset, Solo Mode and the header's context menu.
    convenience init(panel: PanelID, model: EditorModel, badge: String? = nil, rows: [NSView]) {
        let switchable = panel.switchable != nil
        var isOn: (@MainActor () -> Bool)?
        var setOn: (@MainActor (Bool) -> Void)?
        if switchable {
            isOn = { model.isOn(panel) }
            setOn = { on in model.setPanel(panel, on: on) }
        }
        self.init(
            title: developText(panel.title),
            symbol: panel.symbol,
            badge: badge,
            style: .card,
            eyeSlot: true,
            rows: rows,
            actions: Actions(
                isExpanded: { model.expandedPanels.contains(panel) },
                isEdited: { model.isEdited(panel) },
                toggle: { solo in model.togglePanel(panel, solo: solo) },
                reset: { model.resetPanel(panel) },
                isOn: isOn,
                setOn: setOn,
                editedItems: { model.editedItems(panel).map(\.name) },
            ),
        )
        identify(as: "panel.\(panel.rawValue)")
        headerMenu = {
            let menu = NSMenu()
            menu.addItem(NSMenuItem(title: String(
                localized: "Reset \(developText(panel.title))",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )) { model.resetPanel(panel) })
            if switchable {
                let on = model.isOn(panel)
                menu.addItem(NSMenuItem(title: String(
                    localized: "Turn \(developText(panel.title)) \(developText(on ? "Off" : "On"))",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )) {
                    model.setPanel(panel, on: !on)
                })
            }
            menu.addItem(.separator())
            menu.addItem(NSMenuItem(
                title: String(localized: "Solo Mode", table: "Develop", bundle: RedlampLocalization.bundle),
                state: model.soloMode ? .on : .off,
            ) { model.soloMode.toggle() })
            menu.addItem(NSMenuItem(title: String(
                localized: "Expand All Panels",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )) { model.expandedPanels = Set(PanelID.allCases) })
            menu.addItem(NSMenuItem(title: String(
                localized: "Collapse All Panels",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )) { model.expandedPanels = [] })
            return menu
        }
    }
}
