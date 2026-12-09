import RedlampDesign
import RedlampEngineAPI
import RedlampRecipes
import SwiftUI

/// The Camera Bench window (CAM-15): choose photos, see how Redlamp opens them beside the camera's
/// own JPEG, answer one question per camera mode, and send the measurements.
struct CameraBenchView: View {
    @Bindable var model: CameraBenchModel
    let choose: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        Group {
            switch model.phase {
            case .start: start
            case let .reading(done, total): working(
                    String(
                        localized: "Reading \(String(done)) of \(String(total)) files…",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    done,
                    total,
                )
            case let .testing(done, total): working(
                    String(
                        localized: "Testing \(String(done)) of \(String(total)) photos…",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    done,
                    total,
                )
            case .results: results
            }
        }
        .frame(minWidth: 860, minHeight: 560)
        .sheet(isPresented: $model.showsReport) { report }
    }

    // MARK: - Start

    private var start: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(String(localized: "Test Your Camera", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                .font(.title.weight(.semibold))
            Text(String(
                localized: "The bench checks how Redlamp opens your camera's raw files, and compares Redlamp's rendering of each with the JPEG your camera saved inside it. It picks up to eight photos for each camera and raw mode it finds.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
            .fixedSize(horizontal: false, vertical: true)
            Text(
                String(
                    localized: "Your photos stay on this Mac. Only measurements are sent, and only when you choose to, after you've seen exactly what they are.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
            )
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 6) {
                Text(String(localized: "Photos that help most", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                    .font(.headline)
                ForEach(BenchCondition.allCases, id: \.self) {
                    Text(verbatim: "• \(auxiliaryText($0.title))").foregroundStyle(.secondary)
                }
                Text(String(
                    localized: "• Each raw mode your camera offers, such as compressed, uncompressed or a crop mode",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .foregroundStyle(.secondary)
            }
            HStack(spacing: 12) {
                Button(
                    String(
                        localized: "Choose Photos or a Folder…",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    action: choose,
                )
                .keyboardShortcut(.defaultAction)
                if let folder = model.currentFolder() {
                    Button(String(
                        localized: "Use \(folder.lastPathComponent)",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    )) { model.test([folder]) }
                }
            }
            if case let .failed(message) = model.sending {
                Text(message).foregroundStyle(.red)
            }
            Spacer()
        }
        .padding(28)
        .frame(maxWidth: 620, alignment: .leading)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    private func working(_ title: String, _ done: Int, _ total: Int) -> some View {
        VStack(spacing: 14) {
            Text(title)
            ProgressView(value: Double(done), total: Double(max(total, 1)))
                .frame(width: 320)
            Button(String(localized: "Cancel", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                model.cancel()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    // MARK: - Results

    private var results: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                List(model.modes, selection: $model.selectedMode) { mode in
                    HStack(spacing: 8) {
                        VerdictIcon(verdict: mode.verdict)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(mode.mode.camera)
                            Text(mode.mode.label).font(.caption).foregroundStyle(.secondary)
                            Text(String(
                                localized: "\(String(mode.photos.count)) of \(String(mode.candidates)) tested",
                                table: "Auxiliary",
                                bundle: RedlampLocalization.bundle,
                            )).font(.caption)
                                .foregroundStyle(.tertiary)
                        }
                    }
                    .tag(mode.id)
                }
                .overlayScrollers()
                .frame(width: 280)
                Divider()
                if let mode = model.selected {
                    ScrollView { detail(mode).padding(20) }
                        .overlayScrollers()
                } else {
                    Text(String(
                        localized: "No raw files found.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    )).frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            Divider()
            footer
        }
    }

    private func detail(_ mode: CameraBenchModel.Mode) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(mode.mode.camera).font(.title2.weight(.semibold))
                Text(mode.mode.label).foregroundStyle(.secondary)
            }
            VStack(alignment: .leading, spacing: 8) {
                ForEach(mode.checks, id: \.id) { check in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        VerdictIcon(verdict: check.verdict)
                        Text(Self.localizedTitle(check.id)).frame(width: 150, alignment: .leading)
                        Text(check.localizedSummary + (check.tracker.map { " (\($0))" } ?? ""))
                            .foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            pairs(mode)
            question(mode)
            needs(mode)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func pairs(_ mode: CameraBenchModel.Mode) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(
                localized: "Redlamp's rendering, left, and your camera's JPEG",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )).font(.headline)
            ScrollView(.horizontal) {
                HStack(spacing: 16) {
                    ForEach(mode.photos) { photo in
                        VStack(alignment: .leading, spacing: 4) {
                            HStack(spacing: 4) {
                                pairImage(
                                    photo.ours,
                                    missing: String(
                                        localized: "Not rendered",
                                        table: "Auxiliary",
                                        bundle: RedlampLocalization.bundle,
                                    ),
                                )
                                pairImage(
                                    photo.theirs,
                                    missing: String(
                                        localized: "No JPEG in the file",
                                        table: "Auxiliary",
                                        bundle: RedlampLocalization.bundle,
                                    ),
                                )
                            }
                            HStack(spacing: 6) {
                                VerdictIcon(verdict: photo.result.verdict)
                                Text(photo.id.lastPathComponent).font(.caption).foregroundStyle(.secondary)
                            }
                        }
                    }
                }
            }
            .overlayScrollers()
        }
    }

    private func pairImage(_ image: CGImage?, missing: String) -> some View {
        Group {
            if let image {
                Image(decorative: image, scale: 1).resizable().aspectRatio(contentMode: .fit)
            } else {
                Text(missing).font(.caption).foregroundStyle(.secondary).frame(width: 140)
            }
        }
        .frame(height: 140)
    }

    private func question(_ mode: CameraBenchModel.Mode) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(String(
                localized: "Apart from your camera's picture style, do these look like the same photos?",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )).font(.headline)
            Picker("", selection: Binding(
                get: { model.answers[mode.id] },
                set: { model.answers[mode.id] = $0 },
            )) {
                Text(String(localized: "Choose an answer", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                    .tag(CameraBenchAnswer.Choice?.none)
                ForEach(CameraBenchAnswer.Choice.allCases, id: \.self) { choice in
                    Text(auxiliaryText(choice.title)).tag(CameraBenchAnswer.Choice?.some(choice))
                }
            }
            .labelsHidden()
            .fixedSize()
            TextField(
                String(localized: "Anything to add (optional)", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                text: Binding(
                    get: { model.notes[mode.id] ?? "" },
                    set: { model.notes[mode.id] = $0 },
                ),
                axis: .vertical,
            )
            .lineLimit(2 ... 4)
            .frame(maxWidth: 480)
            if let report = model.problemReport(mode), let onReportProblem = model.onReportProblem {
                Button(String(
                    localized: "Report This Problem…",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )) { onReportProblem(report) }
            } else if let url = model.problemURL(mode) {
                Button(String(
                    localized: "Report This Problem…",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )) { openURL(url) }
            }
        }
    }

    @ViewBuilder
    private func needs(_ mode: CameraBenchModel.Mode) -> some View {
        let needed = model.stillNeeded(mode)
        VStack(alignment: .leading, spacing: 6) {
            if !needed.isEmpty {
                Text(String(
                    localized: "This camera still needs",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).font(.headline)
                ForEach(needed, id: \.self) {
                    Text(verbatim: "• \(auxiliaryText($0.title))").foregroundStyle(.secondary)
                }
            }
            if !model.isVerified(mode) {
                Text(
                    String(
                        localized: "Redlamp's tests have no sample of this camera yet. If you're willing to give one photo to the public domain, raw.pixls.us collects them, and it can join the tests.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
                Link(
                    String(
                        localized: "Give a sample on raw.pixls.us",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    destination: URL(string: "https://raw.pixls.us")!,
                )
            }
        }
    }

    private var footer: some View {
        HStack(spacing: 12) {
            TextField(
                String(localized: "Name to credit (optional)", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                text: $model.credit,
            ).frame(width: 220)
            Button(
                String(localized: "Test Other Photos…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                action: choose,
            )
            Spacer()
            switch model.sending {
            case .idle: EmptyView()
            case .sending: ProgressView().controlSize(.small)
            case let .sent(
                id,
                dryRun,
            ): Text(dryRun ? String(
                    localized: "Checked by redlamp.app (a dry run; nothing kept).",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ) :
                    String(
                        localized: "Sent. Thank you (\(String(id.prefix(8)))).",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .foregroundStyle(.secondary)
            case let .failed(message): Text(message).foregroundStyle(.red).lineLimit(2)
            }
            Button(String(localized: "What's Sent…", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                model.showsReport = true
            }
            Button(String(localized: "Send Results", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                model.send()
            }
            .keyboardShortcut(.defaultAction)
            .disabled(!model.canSend)
        }
        .padding(12)
    }

    private var report: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(localized: "What's sent", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                .font(.headline)
            Text(
                String(
                    localized: "Measurements only: no pixels, file names, paths, GPS, serial numbers, owner fields or capture times. The contributor ID is random, kept on this Mac, and only counts contributors.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
            )
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            ScrollView {
                Text(model.reportJSON).font(.system(.caption, design: .monospaced)).textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .overlayScrollers()
            HStack {
                Button(String(
                    localized: "Reset Contributor ID",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )) { model.resetContributor() }
                Spacer()
                Button(String(localized: "Done", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                    model.showsReport = false
                }.keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 640, height: 560)
    }

    static func localizedTitle(_ id: String) -> String {
        let known = title(id)
        return known == id ? id : auxiliaryText(known)
    }

    static func title(_ id: String) -> String {
        switch id {
        case "decode.opens": "Opens"
        case "decode.black": "Black level"
        case "decode.white": "White level"
        case "decode.colour": "Colour matrix"
        case "decode.edges": "Edges"
        case "render.default": "Default rendering"
        case "preview.orientation": "Orientation"
        case "preview.framing": "Framing"
        case "preview.structure": "Detail"
        case "preview.exposure": "Exposure"
        case "preview.cast": "Neutrals"
        case "preview.highlights": "Highlights"
        case "preview.colour": "Colours"
        default: id
        }
    }
}

private struct VerdictIcon: View {
    let verdict: BenchVerdict

    var body: some View {
        switch verdict {
        case .pass: Image(systemName: "checkmark.circle.fill").foregroundStyle(.green).accessibilityLabel(String(
                localized: "Passed",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
        case .warn: Image(systemName: "exclamationmark.triangle.fill").foregroundStyle(.yellow)
            .accessibilityLabel(String(localized: "Warning", table: "Auxiliary", bundle: RedlampLocalization.bundle))
        case .fail: Image(systemName: "xmark.octagon.fill").foregroundStyle(.red).accessibilityLabel(String(
                localized: "Failed",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
        case .skipped: Image(systemName: "minus.circle").foregroundStyle(.secondary).accessibilityLabel(String(
                localized: "Skipped",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }
}
