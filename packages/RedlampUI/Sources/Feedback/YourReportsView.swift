import AppKit
import RedlampDesign
import SwiftUI

/// Help › Your Reports: what this Mac has sent and what's waiting to be, each opening on GitHub,
/// where anyone can read it and its replies, and the crashes and hangs not reported yet, kept for
/// 30 days.
struct YourReportsView: View {
    @Bindable var history: FeedbackHistory
    let dismiss: () -> Void
    /// Closes the list and opens the report on a crash or a hang.
    let review: (PendingIncident) -> Void
    /// Reports with news when the list opened; seen once it has.
    @State private var news: Set<UUID> = []
    @Environment(\.openURL) private var openURL

    static let size = CGSize(width: 620, height: 540)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(String(localized: "Your Reports", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                    .font(.title3.weight(.semibold))
                Spacer()
                if history.isRefreshing {
                    ProgressView().controlSize(.small)
                }
                Button(String(localized: "Check Now", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                    Task { await history.refresh(force: true) }
                }
                .disabled(history.reports.isEmpty || history.isRefreshing)
            }
            Text(
                String(
                    localized: "Reports sent from this Mac. Each opens on GitHub, where anyone can read it and its replies, with or without an account.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
            )
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            if history.reports.isEmpty, history.queued.isEmpty, history.incidents.isEmpty {
                Text(String(
                    localized: "Nothing sent from this Mac yet. Reports you send appear here.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    if !history.incidents.isEmpty {
                        Section(String(
                            localized: "Not reported yet",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            ForEach(history.incidents) { pending in
                                IncidentRow(pending: pending, review: { review(pending) }, remove: {
                                    history.forgetIncident(pending.id)
                                })
                            }
                        }
                    }
                    if !history.queued.isEmpty {
                        Section(String(
                            localized: "Waiting to send",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            ForEach(history.queued) { item in
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.submission.title).lineLimit(2)
                                        Text(
                                            String(
                                                localized: "Saved \(item.queued.formatted(date: .abbreviated, time: .shortened)); sends when redlamp.app can be reached",
                                                table: "Auxiliary",
                                                bundle: RedlampLocalization.bundle,
                                            ),
                                        )
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Button(String(
                                        localized: "Send Now",
                                        table: "Auxiliary",
                                        bundle: RedlampLocalization.bundle,
                                    )) { Task { await history.sendQueued() } }
                                }
                                .contextMenu {
                                    Button(
                                        String(
                                            localized: "Delete",
                                            table: "Auxiliary",
                                            bundle: RedlampLocalization.bundle,
                                        ),
                                        role: .destructive,
                                    ) { history.forget(item.id) }
                                }
                            }
                        }
                    }
                    if !history.reports.isEmpty {
                        Section(String(localized: "Sent", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                            ForEach(history.reports) { report in
                                Button {
                                    openURL(report.status?.url ?? report.url)
                                } label: {
                                    ReportRow(report: report, isNew: news.contains(report.id))
                                }
                                .buttonStyle(.plain)
                                .contextMenu {
                                    Button(String(
                                        localized: "Open on GitHub",
                                        table: "Auxiliary",
                                        bundle: RedlampLocalization.bundle,
                                    )) { openURL(report.status?.url ?? report.url) }
                                    Button(String(
                                        localized: "Copy Link",
                                        table: "Auxiliary",
                                        bundle: RedlampLocalization.bundle,
                                    )) {
                                        NSPasteboard.general.clearContents()
                                        NSPasteboard.general.setString(
                                            (report.status?.url ?? report.url).absoluteString,
                                            forType: .string,
                                        )
                                    }
                                    Divider()
                                    Button(String(
                                        localized: "Remove from List",
                                        table: "Auxiliary",
                                        bundle: RedlampLocalization.bundle,
                                    )) { history.forget(report.id) }
                                }
                            }
                        }
                    }
                }
                .overlayScrollers()
            }
            HStack {
                Toggle(
                    String(
                        localized: "Check for replies and changes",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    isOn: $history.checksForReplies,
                )
                .help(String(
                    localized: "Asks redlamp.app every few hours how your reports are doing",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                Spacer()
                Button(
                    String(localized: "Done", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: dismiss,
                ).keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: Self.size.width, height: Self.size.height)
        .task {
            await history.sendQueued()
            await history.refresh(force: true)
            news = Set(history.reports.filter(\.hasNews).map(\.id))
            history.markSeen()
        }
    }
}

/// A crash or a hang the launch found: what happened, when, and how long it's kept unless it's
/// reported or removed.
private struct IncidentRow: View {
    let pending: PendingIncident
    let review: () -> Void
    let remove: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle")
                .foregroundStyle(.secondary)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text(auxiliaryText(pending.incident.headline)).lineLimit(2)
                Text(details).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Button(String(localized: "Remove", table: "Auxiliary", bundle: RedlampLocalization.bundle), action: remove)
                .help(String(
                    localized: "Removes it from this list. Nothing is sent.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .automationIdentifier("reports.incident.\(pending.id.uuidString).remove")
            Button(
                String(localized: "Review Report…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                action: review,
            )
            .automationIdentifier("reports.incident.\(pending.id.uuidString).review")
        }
        .contextMenu {
            Button(
                String(localized: "Review Report…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                action: review,
            )
            Divider()
            Button(
                String(localized: "Remove from List", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                action: remove,
            )
        }
    }

    /// "14 Oct 2026 at 10:08 · EXC_BAD_ACCESS (SIGSEGV) · kept until 13 Nov 2026".
    private var details: String {
        let incident = pending.incident
        let kept = pending.found.addingTimeInterval(TimeInterval(FeedbackHistory.incidentDays) * 86400)
        return [
            incident.time.formatted(date: .abbreviated, time: .shortened),
            incident.kind == .crash ? incident.exception : incident.duration.map { String(
                localized: "for \(Incident.seconds($0))",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ) },
            String(
                localized: "kept until \(kept.formatted(date: .abbreviated, time: .omitted))",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ),
        ].compactMap(\.self).joined(separator: " · ")
    }
}

private struct ReportRow: View {
    let report: SentReport
    let isNew: Bool

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: symbol)
                .foregroundStyle(.secondary)
                .frame(width: 18)
            VStack(alignment: .leading, spacing: 3) {
                Text(report.status?.title ?? report.title).lineLimit(2)
                Text(details).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if isNew {
                Text(String(localized: "New", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                    .font(.caption.weight(.semibold))
                    .padding(.horizontal, 7)
                    .padding(.vertical, 2)
                    .background(Capsule().fill(Color.accentColor.opacity(0.2)))
            }
            if let status = report.status {
                HStack(spacing: 4) {
                    Image(systemName: status.symbol).foregroundStyle(colour(status))
                    Text(auxiliaryText(status.badge)).foregroundStyle(.secondary)
                }
                .font(.caption.weight(.medium))
                .frame(minWidth: 96, alignment: .leading)
                .help(auxiliaryText(status.summary))
            }
        }
        .contentShape(Rectangle())
    }

    /// GitHub's colours: green while open, purple once completed, grey otherwise.
    private func colour(_ status: IssueStatus) -> Color {
        switch (status.state, status.stateReason) {
        case ("open", _): .green
        case ("closed", "not_planned"), ("closed", "duplicate"), ("missing", _): .secondary
        default: .purple
        }
    }

    private var symbol: String {
        switch report.kind {
        case .bug: "ladybug"
        case .idea: "lightbulb"
        case .question: "questionmark.bubble"
        }
    }

    /// "#12 · 2 replies · Tracked as MSK-18 · Phase 3 · sent 4 Oct 2026"; the state is beside it.
    private var details: String {
        var parts = ["#\(report.number)"]
        if let status = report.status {
            if status.comments > 0 {
                parts.append(status.comments == 1 ? String(
                    localized: "1 reply",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ) : String(
                    localized: "\(String(status.comments)) replies",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
            }
            if let tracker = status.trackerID {
                parts.append(String(
                    localized: "Tracked as \(tracker)",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
            }
            if let milestone = status.milestone {
                parts.append(milestone)
            }
        }
        parts.append(String(
            localized: "sent \(report.sent.formatted(date: .abbreviated, time: .omitted))",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        ))
        return parts.joined(separator: " · ")
    }
}
