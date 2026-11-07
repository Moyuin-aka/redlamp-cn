import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// The Healing tool's options, above its Size, Feather and Opacity sliders: Heal or Clone, a
/// fresh source for the selected spot, and deleting spots.
struct HealToolPanel: View {
    @Environment(EditorModel.self) private var model

    var body: some View {
        @Bindable var model = model
        let selected = model.selectedSpot
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(developText(EditTool.heal.title), systemImage: EditTool.heal.symbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Theme.value)
                Spacer()
                Toggle(
                    String(localized: "Show Spots", table: "Develop", bundle: RedlampLocalization.bundle),
                    isOn: $model.showSpots,
                )
                .toggleStyle(.checkbox)
                .controlSize(.small)
                .font(Theme.captionFont)
                .help(
                    String(
                        localized: "Show the spots, their outlines and pins on the photo (H); hide them to see a fill with nothing over it",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                Button(String(localized: "Reset", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.deleteAllSpots()
                }
                .controlSize(.small)
                .disabled(model.recipe.spots.isEmpty)
                .help(String(localized: "Delete every spot", table: "Develop", bundle: RedlampLocalization.bundle))
            }

            ControlRow(label: String(localized: "Mode", table: "Develop", bundle: RedlampLocalization.bundle)) {
                ChoiceMenu(
                    String(localized: "Mode", table: "Develop", bundle: RedlampLocalization.bundle),
                    selection: Binding(
                        get: { selected?.mode ?? model.spotMode },
                        set: { mode in Task { await model.setSpotMode(mode) } },
                    ),
                )
                .controlSize(.small)
                .help(
                    String(
                        localized: "Remove fills the spot from the photo around it; Heal matches a source to the light around the spot; Clone copies it as it is",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
            }

            if (selected?.mode ?? model.spotMode) == .remove, model.offersGenerativeFill {
                generativeRows(selected)
            }

            ControlRow(label: String(localized: "Click picks", table: "Develop", bundle: RedlampLocalization.bundle)) {
                ChoiceMenu(
                    String(localized: "Click picks", table: "Develop", bundle: RedlampLocalization.bundle),
                    selection: $model.spotPick,
                )
                .controlSize(.small)
                .automationIdentifier("heal.clickPicks")
                .help(
                    String(
                        localized: "Spot adds a spot where you click; Person and Object remove the person or object you click, and Object what you drag a box around or brush over",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                if model.isPickingRegion {
                    ProgressView().controlSize(.small)
                }
            }
            if model.spotPick == .object {
                ControlRow(label: String(localized: "Drag", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    ChoiceMenu(
                        String(localized: "Drag", table: "Develop", bundle: RedlampLocalization.bundle),
                        selection: $model.objectSelection,
                    )
                    .controlSize(.small)
                    .automationIdentifier("heal.objectDrag")
                    .help(
                        String(
                            localized: "What a drag on the photo picks with: a box around the object, or a stroke over it, as in an Objects mask",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ),
                    )
                }
            }
            Toggle(
                String(localized: "Shadows and reflections", table: "Develop", bundle: RedlampLocalization.bundle),
                isOn: $model.removesShadows,
            )
            .toggleStyle(.checkbox)
            .font(Theme.labelFont)
            .help(String(
                localized: "A person or object you pick, or remove from Find, takes its shadow and its reflection with it",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            .padding(.leading, Self.controlInset)
            if let message = model.pickMessage {
                Text(message)
                    .font(Theme.labelFont)
                    .foregroundStyle(Theme.label)
                    .fixedSize(horizontal: false, vertical: true)
            }

            findRow

            Text(hint(selected))
                .font(Theme.labelFont)
                .foregroundStyle(Theme.label)
                .fixedSize(horizontal: false, vertical: true)

            HStack(spacing: 6) {
                Button(String(localized: "Remove Dust", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    Task { await model.removeDust() }
                }
                .controlSize(.small)
                .disabled(model.isFindingDust)
                .help(String(
                    localized: "Find the specks dust on the sensor leaves on smooth areas, and heal them",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
                if model.isMultiSelecting {
                    Button(String(
                        localized: "In \(String(describing: model.selectedCount)) Photos",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )) { Task { await model.removeDustInSelection() } }
                        .controlSize(.small)
                        .disabled(model.isFindingDust || model.settingsSync.progress != nil)
                        .help(
                            String(
                                localized: "Heal the dust found in the same place on the sensor in several of the selected photos, in all of them",
                                table: "Develop",
                                bundle: RedlampLocalization.bundle,
                            ),
                        )
                }
                if let search = model.dustSearch {
                    Text(String(
                        localized: "\(String(describing: search.done)) of \(String(describing: search.total))",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .font(Theme.labelFont)
                    .foregroundStyle(Theme.label)
                } else if model.isFindingDust {
                    ProgressView().controlSize(.small)
                } else if let message = model.dustMessage {
                    Text(message)
                        .font(Theme.labelFont)
                        .foregroundStyle(Theme.label)
                }
            }

            Toggle(
                String(localized: "Visualize Spots", table: "Develop", bundle: RedlampLocalization.bundle),
                isOn: $model.visualizeSpots,
            )
            .toggleStyle(.checkbox)
            .font(Theme.labelFont)
            .help(
                String(
                    localized: "Show the photo's edges in white, so dust and specks stand out; Visualize below sets how much shows",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ),
            )

            HStack(spacing: 6) {
                Button(String(localized: "Find Source", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    Task { await model.findNewSource() }
                }
                .controlSize(.small)
                .disabled(selected?.mode.usesSource != true)
                .help(String(
                    localized: "Find the best source for the spot where it is now",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
                Button(String(localized: "Delete", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    if let id = model.selectedSpotID {
                        model.deleteSpot(id)
                    }
                }
                .controlSize(.small)
                .disabled(selected == nil)
                .help(String(
                    localized: "Delete the selected spot (⌫)",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
                Spacer()
                Button(String(localized: "Done", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.activeTool = .edit
                }
                .controlSize(.small)
                .keyboardShortcut(.return, modifiers: [])
            }
        }
        .padding(Theme.panelPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .task {
            await model.loadThingsToFind()
            await model.loadGenerativeFill()
        }
    }

    /// Where a row's controls start, past its label: for what sits under them without a label.
    private static let controlInset = Theme.labelWidth + Metrics.rowSpacing

    /// What a click and a drag on the photo do, with `selected` the selected spot.
    private func hint(_ selected: RetouchSpot?) -> String {
        switch model.spotPick {
        case .object where model.objectSelection == .rectangle:
            String(
                localized: "Click an object, or drag a box around it, to remove it.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .object where selected?.region?.kind == .objects:
            String(
                localized: "Click an object, or brush over it, to remove it. Brush over a part the selected one left out to add it.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        case .object:
            String(
                localized: "Click an object, or brush over it, to remove it.",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            )
        default:
            selected == nil
                ? String(
                    localized: "Click the photo to add a spot, or drag to brush one. Its source is found nearby.",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Drag the spot or its source to move it, or its handle to resize it.",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
        }
    }

    /// Generative Remove (RM-10): Fill, the model's download, the fill being made, and the selected
    /// spot's fills to choose from, labelled as generated.
    @ViewBuilder private func generativeRows(_ selected: RetouchSpot?) -> some View {
        @Bindable var model = model
        let availability = model.generativeAvailability
        ControlRow(label: String(localized: "Fill", table: "Develop", bundle: RedlampLocalization.bundle)) {
            ChoiceMenu(
                String(localized: "Fill", table: "Develop", bundle: RedlampLocalization.bundle),
                selection: Binding(
                    get: { FillChoice(generative: model.fillsGeneratively) },
                    set: { model.fillsGeneratively = $0 == .generative },
                ),
            )
            .controlSize(.small)
            .help(
                String(
                    localized: "Content-Aware fills from the photo around the spot; Generative repaints it with an image model on this Mac, for areas too large to fill from the photo",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ),
            )
        }
        if model.fillsGeneratively, case let .needsModel(info) = availability {
            NoticeCard(
                String(
                    localized: "Generative fill uses \(String(describing: info.name)), a \(String(describing: info.formattedSize)) download. It runs on this Mac; your photos are never uploaded. Its training data is undisclosed, so what it makes is labelled as generated fill.",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                )
                    + (info.licence.map { String(
                        localized: " Its licence: \($0).",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ) } ?? "")
                    + (model.generativeCaution.map { " \($0)" } ?? ""),
                tone: .caution,
            ) {
                HStack(spacing: 6) {
                    if let url = info.licenceURL {
                        Link(
                            String(localized: "Read the licence", table: "Develop", bundle: RedlampLocalization.bundle),
                            destination: url,
                        ).font(Theme.labelFont)
                    }
                    Spacer()
                    if let fraction = model.generativeDownload {
                        ProgressView(value: fraction).frame(width: 90)
                    } else {
                        Button(String(localized: "Not Now", table: "Develop", bundle: RedlampLocalization.bundle)) {
                            model.fillsGeneratively = false
                        }
                        .controlSize(.small)
                        Button(String(localized: "Download", table: "Develop", bundle: RedlampLocalization.bundle)) {
                            Task { await model.downloadGenerativeModel() }
                        }
                        .controlSize(.small)
                    }
                }
            }
        }
        if let generating = model.generating {
            HStack(spacing: 6) {
                ProgressView(value: generating.progress)
                    .frame(width: 110)
                Text(String(localized: "Generating", table: "Develop", bundle: RedlampLocalization.bundle))
                    .font(Theme.labelFont)
                    .foregroundStyle(Theme.label)
                Spacer()
                Button(String(localized: "Cancel", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.cancelGenerativeFill()
                }
                .controlSize(.small)
            }
        }
        if let selected, selected.mode == .remove {
            if let variations = model.fillVariations(of: selected) {
                HStack(spacing: 6) {
                    Label(
                        String(localized: "Generated fill", table: "Develop", bundle: RedlampLocalization.bundle),
                        systemImage: "sparkles",
                    )
                    .font(Theme.labelFont)
                    .foregroundStyle(Theme.value)
                    .help(String(
                        localized: "This spot is filled by FLUX.2 [klein] 4B, an image model, rather than from the photo",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                    Spacer()
                    if variations.count > 1 {
                        Button { model.showFillVariation(-1) } label: { Image(systemName: "chevron.left") }
                            .buttonStyle(.borderless)
                            .help(String(
                                localized: "The previous fill",
                                table: "Develop",
                                bundle: RedlampLocalization.bundle,
                            ))
                        Text(String(
                            localized: "\(String(describing: variations.index + 1)) of \(String(describing: variations.count))",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ))
                        .font(Theme.labelFont.monospacedDigit())
                        .foregroundStyle(Theme.label)
                        Button { model.showFillVariation(1) } label: { Image(systemName: "chevron.right") }
                            .buttonStyle(.borderless)
                            .help(String(
                                localized: "The next fill",
                                table: "Develop",
                                bundle: RedlampLocalization.bundle,
                            ))
                    }
                }
                HStack(spacing: 6) {
                    Button(String(localized: "More", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        model.fillGeneratively(
                            [selected.id],
                            more: true,
                        )
                    }
                    .controlSize(.small)
                    .disabled(availability != .ready || model.generating != nil)
                    .help(String(
                        localized: "Make \(String(describing: EditorModel.fillVariations)) more fills to choose from",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                    Button(String(localized: "Content-Aware", table: "Develop", bundle: RedlampLocalization.bundle)) {
                        model.useContentAwareFill()
                    }
                    .controlSize(.small)
                    .help(String(
                        localized: "Fill the spot from the photo around it instead",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ))
                }
            } else if availability == .ready, model.generating == nil {
                Button(String(localized: "Fill Generatively", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.fillGeneratively([selected.id])
                }
                .controlSize(.small)
                .help(
                    String(
                        localized: "Repaint this spot with the image model, with \(String(describing: EditorModel.fillVariations)) fills to choose from",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
            }
        }
        if let message = model.generativeMessage {
            NoticeCard(message, tone: .caution, dismiss: { model.generativeMessage = nil })
        }
    }

    /// Find: a thing to look for (or everything), outlined on the photo for a click to remove.
    @ViewBuilder private var findRow: some View {
        @Bindable var model = model
        ControlRow(label: String(localized: "Find", table: "Develop", bundle: RedlampLocalization.bundle)) {
            Picker(
                String(localized: "Find", table: "Develop", bundle: RedlampLocalization.bundle),
                selection: $model.thingToFind,
            ) {
                Text(String(localized: "Everything", table: "Develop", bundle: RedlampLocalization.bundle))
                    .tag(String?.none)
                Divider()
                ForEach(model.thingsToFind, id: \.self) { thing in
                    Text(FoundThingText.display(thing).capitalized).tag(String?.some(thing))
                }
            }
            .labelsHidden()
            .controlSize(.small)
            .fixedSize()
            .disabled(model.thingsToFind.isEmpty)
            Button(String(localized: "Find", table: "Develop", bundle: RedlampLocalization.bundle)) {
                Task { await model.findThings() }
            }
            .controlSize(.small)
            .disabled(model.isFindingThings)
            .help(String(
                localized: "Outline what's chosen wherever it is in the photo; click one to remove it",
                table: "Develop",
                bundle: RedlampLocalization.bundle,
            ))
            if model.isFindingThings {
                ProgressView().controlSize(.small)
            }
        }
        if !model.foundThings.isEmpty {
            HStack(spacing: 6) {
                Button(String(localized: "Remove All", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    Task { await model.removeAllFound() }
                }
                .controlSize(.small)
                .disabled(model.isPickingRegion)
                .help(String(
                    localized: "Remove everything outlined, as one step",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
                Button(String(localized: "Clear", table: "Develop", bundle: RedlampLocalization.bundle)) {
                    model.foundThings = []
                }
                .controlSize(.small)
                .help(String(
                    localized: "Stop outlining what was found",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            }
            .padding(.leading, Self.controlInset)
        }
        if let message = model.findMessage {
            Text(message)
                .font(Theme.labelFont)
                .foregroundStyle(Theme.label)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
