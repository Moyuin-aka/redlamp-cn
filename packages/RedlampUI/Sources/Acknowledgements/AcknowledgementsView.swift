import RedlampDesign
import RedlampEngineAPI
import SwiftUI

/// The Acknowledgements window's content: a sidebar of entries, and the chosen one's notices and
/// licence texts beside it.
struct AcknowledgementsView: View {
    @Bindable var model: AcknowledgementsModel
    let engine: any EditingEngine

    var body: some View {
        HStack(spacing: 0) {
            sidebar
                .frame(width: 220)
            Divider()
            ScrollView {
                detail
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(24)
            }
            .overlayScrollers()
            .id(model.selection)
        }
        .frame(minWidth: 640, minHeight: 400)
        .task {
            model.models = await engine.models()
        }
    }

    private var sidebar: some View {
        List(selection: $model.selection) {
            Section("Redlamp") {
                Label(
                    String(
                        localized: "Licence and Source Code",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    systemImage: "doc.text",
                ).tag(AcknowledgementsModel.Entry.redlamp)
                Label(
                    String(localized: "Trademarks", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    systemImage: "c.circle",
                ).tag(AcknowledgementsModel.Entry.trademarks)
            }
            Section(String(localized: "Built In", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                ForEach(model.components) { component in
                    Text(component.name).tag(AcknowledgementsModel.Entry.component(component.name))
                }
            }
            Section(String(localized: "Downloadable Models", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                if let models = model.models {
                    if models.isEmpty {
                        Text(String(
                            localized: "None in this build",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        )).foregroundStyle(.secondary)
                    }
                    ForEach(models) { info in
                        Text(info.name).tag(AcknowledgementsModel.Entry.model(info.id))
                    }
                } else {
                    ProgressView().controlSize(.small)
                }
            }
        }
        .listStyle(.sidebar)
        .accessibilityIdentifier("acknowledgements.sidebar")
    }

    @ViewBuilder private var detail: some View {
        switch model.selection ?? .redlamp {
        case .redlamp:
            redlamp
        case .trademarks:
            trademarks
        case let .component(name):
            if let component = model.components.first(where: { $0.name == name }) {
                componentDetail(component)
            }
        case let .model(id):
            if let info = model.models?.first(where: { $0.id == id }) {
                modelDetail(info)
            }
        }
    }

    private var redlamp: some View {
        VStack(alignment: .leading, spacing: 12) {
            heading("Redlamp", model.version)
            Text(auxiliaryText(Acknowledgements.redlampNotice))
            Link(
                String(
                    localized: "Redlamp's source code on GitHub",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                destination: model.source,
            )
            texts([Acknowledgements.redlampLicence])
        }
    }

    private var trademarks: some View {
        VStack(alignment: .leading, spacing: 12) {
            heading("Trademarks", nil)
            ForEach(TrademarkNotice.Kind.allCases, id: \.self) { kind in
                Text(auxiliaryText(kind.rawValue)).font(.headline).padding(.top, 4)
                ForEach(TrademarkNotices.all.filter { $0.kind == kind }) { notice in
                    Text(notice.text)
                }
            }
            Text(TrademarkNotices.filmLooks).padding(.top, 4)
            Text(TrademarkNotices.others)
        }
        .textSelection(.enabled)
        .accessibilityIdentifier("acknowledgements.trademarks")
    }

    private func componentDetail(_ component: Acknowledgements.Component) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            heading(component.name, "\(component.version) · \(component.licence)")
            Text(auxiliaryText(component.use))
            if let note = component.note {
                Text(auxiliaryText(note))
            }
            Link(
                String(localized: "Its source code, as built", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                destination: component.source,
            )
            texts(component.texts)
        }
    }

    private func modelDetail(_ info: ModelInfo) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            heading(info.name, ModelLicence.localizedSummary(info))
            Text(info.localizedPurpose)
            if !info.trainingData.isEmpty {
                Text(String(
                    localized: "Trained on \(info.trainingData.joined(separator: "; ")).",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).foregroundStyle(.secondary)
            }
            switch ModelLicence(info) {
            case let .downloaded(file):
                Text(String(
                    localized: "Its licence, which came with its files:",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                licence((try? String(contentsOf: file, encoding: .utf8)) ?? "")
            case let .withDownload(url):
                Text(String(
                    localized: "Its licence comes with its files when it downloads.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                Link(
                    String(localized: "Read its licence", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    destination: url,
                )
            case let .byName(page, standard):
                Text(info.licence.map { name in
                    String(
                        localized: "Its files come without a licence file. Its publisher releases it under the \(name) licence, as the model's page says.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    )
                } ?? String(
                    localized: "Its files come without a licence file. Its publisher releases it under the licence its page names, as the model's page says.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                if let page {
                    Link(
                        String(localized: "The model's page", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                        destination: page,
                    )
                }
                if let standard, let name = info.licence {
                    Link(
                        String(
                            localized: "The \(name) licence",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ),
                        destination: standard,
                    )
                }
            }
        }
    }

    private func heading(_ title: String, _ subtitle: String?) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.title2.weight(.semibold))
            if let subtitle {
                Text(subtitle).foregroundStyle(.secondary)
            }
        }
        .textSelection(.enabled)
    }

    private func texts(_ texts: [Acknowledgements.LicenceText]) -> some View {
        ForEach(texts) { text in
            Text(text.localizedTitle).font(.headline).padding(.top, 8)
            licence(text.contents(in: model.bundle) ?? String(
                localized: "This build is missing \(text.file).",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
        }
    }

    private func licence(_ contents: String) -> some View {
        Text(contents)
            .font(.system(.callout, design: .monospaced))
            .textSelection(.enabled)
            .fixedSize(horizontal: false, vertical: true)
    }
}
