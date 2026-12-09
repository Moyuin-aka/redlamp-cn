import RedlampEngineAPI
import RedlampRecipes
import SwiftUI

#if REDLAMP_APP_STORE
    /// The App Store build has no firmware model (DEC-89), so the Camera Recipe group has nothing here,
    /// as other builds have while its switch is off.
    struct FirmwareModelControls: View {
        var body: some View {
            EmptyView()
        }
    }
#else
    /// The firmware model's simulation and settings in the Camera Recipe group, shown only while
    /// the model's switch is on (TON-49).
    struct FirmwareModelControls: View {
        @Environment(EditorModel.self) private var model

        var body: some View {
            if model.usesFirmwareModel {
                VStack(alignment: .leading, spacing: 0) {
                    ControlRow(label: String(
                        localized: "Simulation",
                        table: "Develop",
                        bundle: RedlampLocalization.bundle,
                    )) { simulationPicker }
                    if let settings = model.firmwareSettings {
                        ControlRow(label: String(
                            localized: "Highlight",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            picker("highlight", settings.highlight, tones) { $0.highlight = $1 }
                        }
                        ControlRow(label: String(
                            localized: "Shadow",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            picker("shadow", settings.shadow, tones) { $0.shadow = $1 }
                        }
                        ControlRow(label: String(
                            localized: "Color",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            picker("color", settings.color, Array(FirmwareLookSettings.colorRange)) { $0.color = $1 }
                        }
                        ControlRow(label: String(
                            localized: "D-Range",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            picker(
                                "dynamic-range", settings.dynamicRange, FirmwareLookSettings.dynamicRanges,
                                format: { "DR\($0)" },
                            ) { $0.dynamicRange = $1 }
                        }
                        if settings.simulation.isMonochrome {
                            ControlRow(label: String(
                                localized: "Warm/Cool",
                                table: "Develop",
                                bundle: RedlampLocalization.bundle,
                            )) {
                                picker("warm-cool", settings.warmCool, Array(FirmwareLookSettings.toningRange)) {
                                    $0.warmCool = $1
                                }
                            }
                            ControlRow(label: String(
                                localized: "Magenta/Green",
                                table: "Develop",
                                bundle: RedlampLocalization.bundle,
                            )) {
                                picker(
                                    "magenta-green",
                                    settings.magentaGreen,
                                    Array(FirmwareLookSettings.toningRange),
                                ) {
                                    $0.magentaGreen = $1
                                }
                            }
                        }
                    }
                }
            }
        }

        private var tones: [Double] {
            stride(
                from: FirmwareLookSettings.toneRange.lowerBound,
                through: FirmwareLookSettings.toneRange.upperBound,
                by: 0.5,
            )
            .map(\.self)
        }

        private var simulationPicker: some View {
            Picker(
                String(localized: "Simulation", table: "Develop", bundle: RedlampLocalization.bundle),
                selection: Binding(
                    get: { model.firmwareSettings?.simulation },
                    set: { simulation in
                        if let simulation {
                            var settings = model.firmwareSettings ?? FirmwareLookSettings(simulation: simulation)
                            settings.simulation = simulation
                            model.setFirmwareLook(settings)
                        } else {
                            model.setFirmwareLook(nil)
                        }
                    },
                ),
            ) {
                Text(String(localized: "None", table: "Develop", bundle: RedlampLocalization.bundle))
                    .tag(FirmwareSimulation?.none)
                Divider()
                ForEach(FirmwareSimulation.allCases.filter { $0.slot != nil }, id: \.self) {
                    Text($0.localizedName).tag(FirmwareSimulation?.some($0))
                }
                Divider()
                ForEach(FirmwareSimulation.allCases.filter { $0.slot == nil }, id: \.self) {
                    Text($0.localizedName).tag(FirmwareSimulation?.some($0))
                }
            }
            .labelsHidden()
            .controlSize(.small)
            .accessibilityIdentifier("develop.firmware-model.simulation")
        }

        private func picker<Value: Hashable & Comparable & SignedNumeric>(
            _ id: String,
            _ value: Value,
            _ values: [Value],
            format: @escaping (Value) -> String = { "\($0 > 0 ? "+" : "")\($0)" },
            _ update: @escaping (inout FirmwareLookSettings, Value) -> Void,
        ) -> some View {
            Picker("", selection: Binding(
                get: { value },
                set: { new in model.updateFirmwareLook { update(&$0, new) } },
            )) {
                ForEach(values, id: \.self) { Text(format($0)).tag($0) }
            }
            .labelsHidden()
            .controlSize(.small)
            .accessibilityIdentifier("develop.firmware-model.\(id)")
        }
    }
#endif
