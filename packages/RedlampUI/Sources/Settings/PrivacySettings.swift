import SwiftUI

/// Settings › Privacy: whether Redlamp keeps an activity log (UX-52).
struct PrivacySettings: View {
    @Bindable var activityLog: ActivityLogSetting

    var body: some View {
        Form {
            Section {
                Toggle(
                    String(localized: "Keep an activity log", table: "Settings", bundle: RedlampLocalization.bundle),
                    isOn: $activityLog.isOn,
                )
                .accessibilityIdentifier("settings.privacy.activity-log")
            } header: {
                Text(String(localized: "Activity Log", table: "Settings", bundle: RedlampLocalization.bundle))
            } footer: {
                Text(String(localized: """
                As you work, Redlamp notes the tools, panels and edits you use, the messages it shows, \
                and the photos and folders you open, so that a report can say what led to a problem. \
                The log stays on this Mac, and nothing leaves it unless you send a report that includes it \
                from Help › Report a Bug or Send Feedback. Turned off, Redlamp keeps no log and deletes \
                the one it has kept, and reports go without it.
                """, table: "Settings", bundle: RedlampLocalization.bundle))
                    .formFooter()
            }
        }
        .overlayScrollers()
        .formStyle(.grouped)
        .fixedSize(horizontal: false, vertical: true)
    }
}
