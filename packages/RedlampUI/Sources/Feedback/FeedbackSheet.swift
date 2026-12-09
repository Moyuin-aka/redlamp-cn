import AppKit
import RedlampDesign
import SwiftUI
import UniformTypeIdentifiers

/// Report a Bug or Send Feedback: a note asking people to be kind, then the report, then
/// what became of it.
struct FeedbackSheet: View {
    @Bindable var sheet: FeedbackSheetModel
    /// `size`'s height, or less on a short window: the report's fields scroll above its buttons.
    var height = Self.size.height
    let dismiss: () -> Void
    /// Closes the sheet and opens Your Reports.
    let showReports: () -> Void

    static let size = CGSize(width: 620, height: 780)
    /// A report on a crash or a hang asks for less.
    static let incidentSize = CGSize(width: 620, height: 660)

    var body: some View {
        Group {
            switch sheet.phase {
            case .note:
                FeedbackNote(accept: sheet.acceptNote, dismiss: dismiss)
            case .form, .sending:
                FeedbackForm(sheet: sheet, dismiss: dismiss, showReports: showReports)
            case let .sent(result):
                FeedbackSent(result: result, dismiss: dismiss)
            case .queued:
                FeedbackQueued(dismiss: dismiss, showReports: showReports)
            }
        }
        .frame(width: Self.size.width, height: height)
    }
}

/// Shown the first time, and again whenever its words change.
private struct FeedbackNote: View {
    let accept: () -> Void
    let dismiss: () -> Void

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            Image(systemName: "hand.wave")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.secondary)
            Text(String(localized: "Before you send a report", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                .font(.title2.weight(.semibold))
            VStack(alignment: .leading, spacing: 14) {
                Text(
                    String(
                        localized: "Redlamp is made by one person, and every report is read by that person. Bugs get looked into, and ideas shape what comes next.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                Text(
                    String(
                        localized: "Reports are posted on GitHub, in Redlamp's public issues, where anyone can read them. You'll see everything a report holds before you send it, and nothing that names you, your files or where they are goes with it unless you add it.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                Text(
                    String(
                        localized: "Please keep it friendly and constructive. Saying what you saw, and what you expected instead, helps most.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                Text(String(
                    localized: "Thank you for helping make Redlamp better.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .fontWeight(.medium)
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: 460, alignment: .leading)
            Spacer()
            HStack {
                Spacer()
                Button(
                    String(localized: "Cancel", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    role: .cancel,
                    action: dismiss,
                ).keyboardShortcut(.cancelAction)
                Button(
                    String(localized: "Continue", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: accept,
                ).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
    }
}

private struct FeedbackForm: View {
    @Bindable var sheet: FeedbackSheetModel
    let dismiss: () -> Void
    let showReports: () -> Void
    @Environment(\.openURL) private var openURL
    @State private var choosingArea = false
    @State private var previewing = false

    private var kind: FeedbackReport.Kind {
        sheet.report.kind
    }

    var body: some View {
        VStack(spacing: 0) {
            Form {
                if let incident = sheet.report.incident {
                    IncidentSections(sheet: sheet, incident: incident, preview: { previewing = true })
                } else {
                    reportSections
                }
                hearingBack
            }
            .overlayScrollers()
            .formStyle(.grouped)

            Divider()
            footer
                .padding(.horizontal, 20)
                .padding(.vertical, 14)
        }
        .disabled(sheet.phase == .sending)
        .sheet(isPresented: $previewing) {
            ReportPreview(
                title: sheet.previewTitle, labels: sheet.outgoing.labels, issue: sheet.previewBody,
                attachments: sheet.screenshots
                    .map(\.source) + (sheet.outgoing.includesDetails ? [FeedbackReport.diagnosticsName] : []),
                done: { previewing = false },
            )
        }
    }

    @ViewBuilder private var reportSections: some View {
        if sheet.restoredDraft {
            Section {
                HStack {
                    Text(String(
                        localized: "Your unsent report is back as you left it.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    )).foregroundStyle(.secondary)
                    Spacer()
                    Button(
                        String(localized: "Start Over", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                        action: sheet.startOver,
                    )
                }
            }
        }
        Section {
            Picker(
                String(localized: "Kind", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                selection: $sheet.report.kind,
            ) {
                ForEach(FeedbackReport.Kind.allCases) { Text(auxiliaryText($0.title)).tag($0) }
            }
            .pickerStyle(.segmented)
            LabeledContent(String(localized: "Area", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                Button {
                    choosingArea = true
                } label: {
                    HStack(spacing: 4) {
                        Text(sheet.report.topic?.localizedPath ?? String(
                            localized: "Choose an area…",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ))
                        Image(systemName: "chevron.up.chevron.down").font(.caption2)
                    }
                }
                .popover(isPresented: $choosingArea, arrowEdge: .trailing) {
                    AreaPicker(
                        featureID: $sheet.report.featureID,
                        suggestion: sheet.context.suggestedTopic,
                        done: { choosingArea = false },
                    )
                }
            }
        } footer: {
            if sheet.isSuggested {
                Text(String(
                    localized: "Suggested from what you were doing. Change it if it's about something else.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).formFooter()
            }
        }

        Section {
            TextField(titlePrompt, text: $sheet.report.title, prompt: Text(titlePlaceholder))
            WordsField(label: bodyLabel, text: $sheet.report.body, height: 96)
            if kind != .question {
                WordsField(
                    label: kind == .bug ? String(
                        localized: "What did you expect?",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ) : String(localized: "How could it work?", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    text: $sheet.report.expected,
                    height: 60,
                )
            }
            if kind == .bug {
                WordsField(
                    label: String(
                        localized: "Steps to reproduce",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    text: $sheet.report.steps,
                    height: 70,
                )
                HStack {
                    Spacer()
                    Button(
                        String(
                            localized: "Insert Recent Steps",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ),
                        action: sheet.insertRecentSteps,
                    )
                    .help(String(
                        localized: "Adds the last things you did, from the activity this report includes",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .disabled(sheet.context.activity.isEmpty)
                }
                Picker(
                    String(localized: "How often?", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    selection: $sheet.report.frequency,
                ) {
                    Text(String(localized: "Not sure", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                        .tag(FeedbackReport.Frequency?.none)
                    ForEach(FeedbackReport.Frequency.allCases) { Text(auxiliaryText($0.title)).tag(Optional($0)) }
                }
                if sheet.context.photo != nil {
                    Picker(
                        String(localized: "Other photos too?", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                        selection: $sheet.report.otherPhotos,
                    ) {
                        Text(String(localized: "Not sure", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                            .tag(FeedbackReport.OtherPhotos?.none)
                        ForEach(FeedbackReport.OtherPhotos.allCases) { Text(auxiliaryText($0.title)).tag(Optional($0)) }
                    }
                }
            }
        }

        ScreenshotsSection(sheet: sheet)

        Section {
            Toggle(
                String(
                    localized: "About what I was doing just now",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                isOn: $sheet.aboutSession,
            )
            Group {
                Toggle(
                    String(
                        localized: "The photo, its edit and its history",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                    isOn: $sheet.report.details.photo,
                )
                .disabled(sheet.context.photo == nil)
                Toggle(
                    sheet.context.activityLog
                        ? String(
                            localized: "What I did in the last 15 minutes, and the editor's state",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        )
                        : String(
                            localized: "The editor's state and the messages on screen",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ),
                    isOn: $sheet.report.details.activity,
                )
                .automationIdentifier("feedback.details.activity")
                Toggle(
                    String(localized: "Redlamp's log", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    isOn: $sheet.report.details.log,
                )
            }
            .padding(.leading, 18)
            Toggle(
                String(
                    localized: "The Mac and the Redlamp build",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                isOn: $sheet.report.details.system,
            )
            Toggle(
                String(
                    localized: "File names (otherwise Photo A, Photo B)",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                isOn: $sheet.report.details.fileNames,
            )
            HStack {
                Spacer()
                Button(String(
                    localized: "Preview the Report…",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )) { previewing = true }
            }
        } header: {
            Text(String(localized: "Included with your report", table: "Auxiliary", bundle: RedlampLocalization.bundle))
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                ActivityLogNote(isOn: sheet.context.activityLog)
                Text(String(
                    localized: "Paths, folder names, location and serial numbers are never included.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).formFooter()
            }
        }
    }

    private var hearingBack: some View {
        Section {
            TextField(
                String(localized: "GitHub username", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                text: $sheet.report.githubUsername,
                prompt: Text(String(localized: "Optional", table: "Auxiliary", bundle: RedlampLocalization.bundle)),
            )
            HStack {
                Spacer()
                Button(
                    String(localized: "Your Reports…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: showReports,
                )
            }
        } header: {
            Text(String(localized: "Hearing back", table: "Auxiliary", bundle: RedlampLocalization.bundle))
        } footer: {
            Text(
                String(
                    localized: "With a GitHub account, you're mentioned in the report and notified of replies. Either way, Help › Your Reports lists what you've sent, with a link to each report.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
            )
            .formFooter()
        }
    }

    private var footer: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let error = sheet.error {
                Label(error, systemImage: "exclamationmark.triangle.fill")
                    .symbolRenderingMode(.multicolor)
                    .font(.callout)
                HStack {
                    if sheet.unreachable {
                        Button(
                            String(
                                localized: "Send When Online",
                                table: "Auxiliary",
                                bundle: RedlampLocalization.bundle,
                            ),
                            action: sheet.queue,
                        )
                        .help(String(
                            localized: "Keep the report and send it the next time Redlamp can reach redlamp.app",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ))
                    }
                    Button(
                        String(localized: "Save Report…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                        action: saveReport,
                    )
                    Button(
                        String(
                            localized: "File on GitHub Instead…",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ),
                        action: fileOnGitHub,
                    )
                    .help(String(
                        localized: "Opens GitHub's new-issue page and copies the whole report; needs a GitHub account",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ))
                }
            }
            HStack {
                Text(sheet.dryRun
                    ? String(
                        localized: "Debug build: sending is a dry run, and files nothing.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    )
                    : String(
                        localized: "Reports are public. Please be kind: a person reads every one.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ))
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Spacer()
                if sheet.phase == .sending {
                    ProgressView().controlSize(.small)
                }
                Button(
                    String(localized: "Cancel", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    role: .cancel,
                    action: dismiss,
                )
                .keyboardShortcut(.cancelAction)
                .automationIdentifier("feedback.cancel")
                Button(sheet.error == nil ? String(
                    localized: "Send Report",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ) : String(localized: "Try Again", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                    Task { await sheet.send() }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!sheet.canSend)
                .automationIdentifier("feedback.send")
            }
        }
    }

    private func saveReport() {
        guard let submission = try? sheet.submission() else { return }
        let panel = NSSavePanel()
        panel.nameFieldStringValue = "Redlamp Report \(Date().formatted(.iso8601.year().month().day()))"
        panel.message = String(
            localized: "Saves the report as a folder: report.md, its screenshots and diagnostics.json.",
            table: "Auxiliary",
            bundle: RedlampLocalization.bundle,
        )
        guard panel.runModal() == .OK, let url = panel.url else { return }
        do {
            try FeedbackFallbacks.save(submission, to: url)
        } catch {
            sheet.error = String(
                localized: "The report couldn't be saved: \(error.localizedDescription)",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    private func fileOnGitHub() {
        guard let submission = try? sheet.submission() else { return }
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setString(FeedbackFallbacks.clipboardText(for: submission), forType: .string)
        openURL(FeedbackFallbacks.newIssueURL(for: submission))
    }

    private var titlePrompt: String {
        String(localized: "Title", table: "Auxiliary", bundle: RedlampLocalization.bundle)
    }

    private var titlePlaceholder: String {
        switch kind {
        case .bug: String(
                localized: "What went wrong, in a line",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .idea: String(
                localized: "What you'd like, in a line",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .question: String(
                localized: "Your question, in a line",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
    }

    private var bodyLabel: String {
        switch kind {
        case .bug: String(localized: "What happened?", table: "Auxiliary", bundle: RedlampLocalization.bundle)
        case .idea: String(
                localized: "What would you like to do?",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        case .question: String(
                localized: "Your question or message",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )
        }
    }
}

/// A report on a crash or a hang: what it's about, a title and a line of the person's own, kept
/// short, and what goes with it. It's a bug, filed under Crashes or Freezes; no screenshot, photo
/// or log of this session goes with it.
private struct IncidentSections: View {
    @Bindable var sheet: FeedbackSheetModel
    let incident: PendingIncident
    let preview: () -> Void

    var body: some View {
        Section {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Image(systemName: "exclamationmark.triangle.fill").symbolRenderingMode(.multicolor)
                VStack(alignment: .leading, spacing: 3) {
                    Text(auxiliaryText(incident.incident.headline)).fontWeight(.semibold)
                    Text(about).font(.callout).foregroundStyle(.secondary)
                }
            }
            Picker(
                String(localized: "Kind", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                selection: $sheet.report.kind,
            ) {
                ForEach(FeedbackReport.Kind.allCases) { Text(auxiliaryText($0.title)).tag($0) }
            }
            .pickerStyle(.segmented)
            .disabled(true)
            .help(String(
                localized: "A report on a crash or a hang is a bug",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
            LabeledContent(
                String(localized: "Area", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                value: sheet.report.topic?.localizedPath ?? "",
            )
        }

        Section {
            TextField(
                String(localized: "Title", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                text: $sheet.report.title,
                prompt: Text(String(
                    localized: "What went wrong, in a line",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )),
            )
            .automationIdentifier("feedback.title")
            WordsField(
                label: String(
                    localized: "What were you doing?",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                text: $sheet.report.body,
                height: 80,
            )
            .automationIdentifier("feedback.words")
        } footer: {
            Text(sheet.report.details.incident
                ? String(
                    localized: "Optional. Anything you remember about what led to it helps.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )
                : String(
                    localized: "Without what happened, the report needs your own words.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .formFooter()
        }

        Section {
            Toggle(
                String(
                    localized: "What happened, with the threads' stacks",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                isOn: $sheet.report.details.incident,
            )
            .automationIdentifier("feedback.details.incident")
            Toggle(
                String(
                    localized: "What I did in the 15 minutes before it",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                isOn: $sheet.report.details.activity,
            )
            .disabled(!sheet.context.activityLog)
            .automationIdentifier("feedback.details.activity")
            Toggle(
                String(
                    localized: "The Mac and the Redlamp build",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
                isOn: $sheet.report.details.system,
            )
            .automationIdentifier("feedback.details.system")
            HStack {
                Spacer()
                Button(
                    String(localized: "Preview the Report…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: preview,
                )
                .automationIdentifier("feedback.preview")
            }
        } header: {
            Text(String(localized: "Included with your report", table: "Auxiliary", bundle: RedlampLocalization.bundle))
        } footer: {
            VStack(alignment: .leading, spacing: 6) {
                ActivityLogNote(isOn: sheet.context.activityLog)
                Text(
                    String(
                        localized: "Photos are named Photo A, Photo B. Paths, folder names, location and serial numbers are never included.",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    ),
                )
                .formFooter()
            }
        }
    }

    /// "Today at 10:08, for 14 s, in Redlamp 0.3.2-alpha (431)".
    private var about: String {
        let incident = incident.incident
        return [
            IncidentBanner.when(incident.time),
            incident.kind == .hang ? incident.duration.map { "for \(Incident.seconds($0))" } : nil,
            incident.version.map { "in Redlamp \($0)" },
        ].compactMap(\.self).joined(separator: ", ")
    }
}

/// What the activity in a report holds and where it comes from, or that the activity log is off and none goes with it.
private struct ActivityLogNote: View {
    let isOn: Bool

    var body: some View {
        Text(isOn ? Self.on : Self.off)
            .formFooter()
            .automationIdentifier(isOn ? "feedback.activity-log.on" : "feedback.activity-log.off")
    }

    static let on = String(
        localized: "What you did comes from Redlamp's activity log: the tools, panels and edits you used, the messages Redlamp showed and the photos you opened, named Photo A, Photo B. The log stays on this Mac and leaves it only in a report you send. Settings › Privacy turns it off.",
        table: "Auxiliary",
        bundle: RedlampLocalization.bundle,
    )
    static let off = String(
        localized: "The activity log is off in Settings › Privacy, so nothing you did goes with this report.",
        table: "Auxiliary",
        bundle: RedlampLocalization.bundle,
    )
}

/// A labelled text box for the person's own words.
private struct WordsField: View {
    let label: String
    @Binding var text: String
    let height: CGFloat

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
            TextEditor(text: $text)
                .overlayScrollers()
                .font(.body)
                .frame(height: height)
                .scrollContentBackground(.hidden)
                .padding(4)
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(0.04)))
                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(Color.primary.opacity(0.12)))
        }
    }
}

private struct ScreenshotsSection: View {
    @Bindable var sheet: FeedbackSheetModel

    var body: some View {
        Section {
            if let shot = sheet.windowShot {
                HStack(alignment: .top, spacing: 12) {
                    Thumbnail(jpeg: shot.jpeg)
                    VStack(alignment: .leading, spacing: 4) {
                        Toggle(
                            String(
                                localized: "Include this screenshot of Redlamp's window",
                                table: "Auxiliary",
                                bundle: RedlampLocalization.bundle,
                            ),
                            isOn: $sheet.includesWindowShot,
                        )
                        Text(
                            String(
                                localized: "It shows your photo and its file name, as they were when you opened this, and it will be public.",
                                table: "Auxiliary",
                                bundle: RedlampLocalization.bundle,
                            ),
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    }
                }
            }
            ForEach(sheet.report.screenshots) { shot in
                HStack(spacing: 12) {
                    Thumbnail(jpeg: shot.jpeg)
                    Text(shot.source).lineLimit(1).truncationMode(.middle)
                    Spacer()
                    Button(String(localized: "Remove", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                        sheet.removeScreenshot(shot.id)
                    }
                }
            }
            HStack {
                Button(
                    String(localized: "Add Image…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: chooseImages,
                )
                Button(String(localized: "Paste", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                    if let shot = Screenshots.fromPasteboard() {
                        sheet.add(shot)
                    }
                }
                Spacer()
                Text(String(
                    localized: "Up to \(String(FeedbackReport.screenshotLimit))",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).font(.caption).foregroundStyle(.secondary)
            }
            .disabled(!sheet.canAddScreenshot)
        } header: {
            Text(String(localized: "Screenshots", table: "Auxiliary", bundle: RedlampLocalization.bundle))
        } footer: {
            Text(
                String(
                    localized: "Images lose their metadata, location included, before they're sent. To show a video, add it to the report on GitHub once it's sent.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ),
            )
            .formFooter()
        }
        .dropDestination(for: URL.self) { urls, _ in
            let shots = urls.compactMap(Screenshots.screenshot(url:))
            shots.forEach(sheet.add)
            return !shots.isEmpty
        }
    }

    private func chooseImages() {
        let panel = NSOpenPanel()
        panel.allowedContentTypes = [.image]
        panel.allowsMultipleSelection = true
        panel.prompt = String(localized: "Add", table: "Auxiliary", bundle: RedlampLocalization.bundle)
        guard panel.runModal() == .OK else { return }
        panel.urls.compactMap(Screenshots.screenshot(url:)).forEach(sheet.add)
    }
}

private struct Thumbnail: View {
    let jpeg: Data

    var body: some View {
        Group {
            if let image = NSImage(data: jpeg) {
                Image(nsImage: image).resizable().aspectRatio(contentMode: .fit)
            } else {
                Color.secondary.opacity(0.1)
            }
        }
        .frame(width: 96, height: 60)
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .overlay(RoundedRectangle(cornerRadius: 4).strokeBorder(Color.primary.opacity(0.12)))
    }
}

/// The issue exactly as it will be filed, before it's sent.
private struct ReportPreview: View {
    let title: String
    let labels: [String]
    let issue: String
    let attachments: [String]
    let done: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(String(
                localized: "The report, as it will appear on GitHub",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            )).font(.headline)
            Text(title).font(.title3.weight(.semibold)).textSelection(.enabled)
            HStack(spacing: 6) {
                ForEach(labels, id: \.self) { label in
                    Text(label)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Capsule().fill(Color.primary.opacity(0.08)))
                }
            }
            if !attachments.isEmpty {
                Text(String(
                    localized: "Attached: \(attachments.joined(separator: ", "))",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).font(.caption).foregroundStyle(.secondary)
            }
            ScrollView {
                Text(issue)
                    .font(.system(size: 11, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
            }
            .overlayScrollers()
            .background(RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(0.04)))
            HStack {
                Button(String(localized: "Copy", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString("# \(title)\n\n\(issue)", forType: .string)
                }
                Spacer()
                Button(String(localized: "Done", table: "Auxiliary", bundle: RedlampLocalization.bundle), action: done)
                    .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 660, height: 660)
    }
}

private struct FeedbackQueued: View {
    let dismiss: () -> Void
    let showReports: () -> Void

    var body: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "tray.and.arrow.up")
                .font(.system(size: 40, weight: .light))
                .foregroundStyle(.secondary)
            Text(String(localized: "Saved, to send later", table: "Auxiliary", bundle: RedlampLocalization.bundle))
                .font(.title2.weight(.semibold))
            Text(String(
                localized: "Redlamp sends it the next time it can reach redlamp.app. Until then it waits in Your Reports.",
                table: "Auxiliary",
                bundle: RedlampLocalization.bundle,
            ))
            .font(.callout)
            .foregroundStyle(.secondary)
            .frame(maxWidth: 420)
            .multilineTextAlignment(.center)
            Spacer()
            HStack {
                Button(
                    String(localized: "Your Reports…", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: showReports,
                )
                Spacer()
                Button(
                    String(localized: "Done", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: dismiss,
                ).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
    }
}

private struct FeedbackSent: View {
    let result: FeedbackResult
    let dismiss: () -> Void
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(spacing: 18) {
            switch result {
            case let .filed(number, url):
                Spacer()
                Image(systemName: "checkmark.circle")
                    .font(.system(size: 44, weight: .light))
                    .foregroundStyle(.green)
                Text(String(
                    localized: "Thank you. Report #\(String(number)) is on GitHub.",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .font(.title2.weight(.semibold))
                VStack(alignment: .leading, spacing: 10) {
                    Text(
                        String(
                            localized: "Help › Your Reports lists it with its status, and links to it. You don't need a GitHub account to read it or its replies.",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ),
                    )
                    Text(
                        String(
                            localized: "To add a video, open the report on GitHub and drag the video into a comment. That needs a GitHub account.",
                            table: "Auxiliary",
                            bundle: RedlampLocalization.bundle,
                        ),
                    )
                }
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: 460, alignment: .leading)
                HStack {
                    Button(String(localized: "Copy Link", table: "Auxiliary", bundle: RedlampLocalization.bundle)) {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(url.absoluteString, forType: .string)
                    }
                    Button(String(
                        localized: "Open on GitHub",
                        table: "Auxiliary",
                        bundle: RedlampLocalization.bundle,
                    )) {
                        openURL(url)
                    }
                }
                Spacer()
            case let .dryRun(title, body, labels):
                Text(String(
                    localized: "Dry run: nothing was filed",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                )).font(.title3.weight(.semibold))
                Text(String(
                    localized: "The relay would have filed this issue, labelled \(labels.joined(separator: ", ")).",
                    table: "Auxiliary",
                    bundle: RedlampLocalization.bundle,
                ))
                .font(.callout)
                .foregroundStyle(.secondary)
                ScrollView {
                    Text("# \(title)\n\n\(body)")
                        .font(.system(size: 11, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                }
                .overlayScrollers()
                .background(RoundedRectangle(cornerRadius: 6).fill(Color.primary.opacity(0.04)))
            }
            HStack {
                Spacer()
                Button(
                    String(localized: "Done", table: "Auxiliary", bundle: RedlampLocalization.bundle),
                    action: dismiss,
                ).keyboardShortcut(.defaultAction)
            }
        }
        .padding(24)
    }
}
