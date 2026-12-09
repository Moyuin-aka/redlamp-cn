import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// Settings › Models: the models Redlamp downloads on first use, with their size and state.
struct ModelsSettings: View {
    let engine: any EditingEngine
    @State private var models: [ModelInfo] = []
    @State private var progress: [String: Double] = [:]
    @State private var failure: String?
    @AppStorage("app.redlamp.evaluationModels") private var evaluationModels = false

    var body: some View {
        Form {
            Section {
                if models.isEmpty {
                    Text(String(
                        localized: "No downloadable models.",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    )).foregroundStyle(.secondary)
                }
                ForEach(models) { model in
                    row(model)
                }
            } footer: {
                Text(String(localized: """
                Subject, Background and People masks use models built into macOS. Sky is estimated from the \
                photo's colours until Segment Anything 2.1 and Depth Anything 3 are here, which find the sky that \
                branches, wires and buildings cut off. Others are downloaded only when you first use them. Every \
                model runs on this Mac: photos are never uploaded.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
            Section {
                Toggle(
                    String(
                        localized: "Offer models awaiting licence review",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    ),
                    isOn: $evaluationModels,
                )
                .onChange(of: evaluationModels) { Task { await refresh() } }
            } footer: {
                Text(String(localized: """
                For evaluation: models whose training data's terms are still being reviewed. Masks made \
                with them are kept in your edits either way.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
            if let failure {
                Section {
                    Label(failure, systemImage: "exclamationmark.triangle")
                }
            }
        }
        .overlayScrollers()
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
        .task { await refresh() }
    }

    private func row(_ model: ModelInfo) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(model.name)
                Text(model.localizedPurpose).font(.caption).foregroundStyle(.secondary)
                if let licence = model.licence {
                    HStack(spacing: 4) {
                        Text(String(
                            localized: "Licence: \(licence)",
                            table: "Settings",
                            bundle: RedlampLocalization.bundle,
                        ))
                        if let url = model.licenceURL {
                            Link(
                                String(localized: "Read it", table: "Settings", bundle: RedlampLocalization.bundle),
                                destination: url,
                            )
                        }
                    }
                    .font(.caption).foregroundStyle(.secondary)
                }
                if !model.trainingData.isEmpty {
                    Text(String(
                        localized: "Trained on \(model.trainingData.joined(separator: "; ")).",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .font(.caption).foregroundStyle(.secondary)
                }
                if !model.isCleared {
                    Text(model.decision.map { String(
                        localized: "Awaiting licence review (\($0)).",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    ) } ?? String(
                        localized: "Awaiting licence review.",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .font(.caption).foregroundStyle(.orange)
                }
                if let note = model.localizedMemoryNote, model.state != .ready {
                    Text(note).font(.caption).foregroundStyle(.secondary)
                }
                if let note = model.localizedUntestedNote {
                    Text(note).font(.caption).foregroundStyle(.orange)
                }
            }
            Spacer()
            if let fraction = progress[model.id] {
                ProgressView(value: fraction).frame(width: 90)
            } else {
                switch model.state {
                case .ready:
                    Button(String(localized: "Remove", table: "Settings", bundle: RedlampLocalization.bundle)) {
                        Task { await remove(model) }
                    }
                case .downloading:
                    ProgressView().controlSize(.small)
                case .notDownloaded where !model.isPublished:
                    Text(String(localized: "Not published", table: "Settings", bundle: RedlampLocalization.bundle))
                        .foregroundStyle(.secondary)
                case .notDownloaded where !model.fitsThisMac:
                    Text(String(localized: "Not for this Mac", table: "Settings", bundle: RedlampLocalization.bundle))
                        .foregroundStyle(.secondary)
                case .notDownloaded:
                    Button(String(
                        localized: "Download \(model.formattedSize)",
                        table: "Settings",
                        bundle: RedlampLocalization.bundle,
                    )) { Task { await download(model) } }
                }
            }
        }
    }

    private func refresh() async {
        models = await engine.models()
    }

    private func download(_ model: ModelInfo) async {
        failure = nil
        progress[model.id] = 0
        defer { progress[model.id] = nil }
        do {
            try await engine.downloadModel(model.id) { fraction in
                Task { @MainActor in progress[model.id] = fraction }
            }
        } catch {
            failure = String(
                localized: "\(model.name) couldn't be downloaded: \(String(describing: error))",
                table: "Settings",
                bundle: RedlampLocalization.bundle,
            )
        }
        await refresh()
    }

    private func remove(_ model: ModelInfo) async {
        failure = nil
        do {
            try await engine.removeModel(model.id)
        } catch {
            failure = String(
                localized: "\(model.name) couldn't be removed: \(String(describing: error))",
                table: "Settings",
                bundle: RedlampLocalization.bundle,
            )
        }
        await refresh()
    }
}
