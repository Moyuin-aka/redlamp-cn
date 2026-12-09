import SwiftUI

/// Develop's photo downloading its original from iCloud (LIB-60), over its preview: the download's ring, what it says
/// (Downloading from iCloud, 18 of 42 MB) and Cancel; once it stopped, Download Again, or Try Again after a failure.
struct OriginalDownloadStatus: View {
    let download: OriginalDownload
    let cancel: () -> Void
    let again: () -> Void

    var body: some View {
        HStack(spacing: 10) {
            if download.isDownloading {
                if let fraction = download.fraction {
                    ProgressView(value: fraction)
                        .progressViewStyle(.circular)
                        .controlSize(.small)
                } else {
                    ProgressView()
                        .controlSize(.small)
                }
            } else {
                Image(systemName: download.state == .cancelled ? "icloud.and.arrow.down" : "exclamationmark.icloud")
            }
            Text(download.text)
                .monospacedDigit()
            if download.isDownloading {
                Button(
                    String(localized: "Cancel", table: "Develop", bundle: RedlampLocalization.bundle),
                    action: cancel,
                )
                .buttonStyle(.borderless)
                .automationIdentifier("develop.download.cancel")
                .help(String(
                    localized: "Stop downloading this photo's original: it stays on its preview",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            } else {
                Button(
                    download
                        .state == .cancelled ?
                        String(localized: "Download Again", table: "Develop", bundle: RedlampLocalization.bundle) :
                        String(
                            localized: "Try Again",
                            table: "Develop",
                            bundle: RedlampLocalization.bundle,
                        ),
                    action: again,
                )
                .buttonStyle(.borderless)
                .automationIdentifier("develop.download.again")
                .help(String(
                    localized: "Download this photo's original from iCloud to edit it",
                    table: "Develop",
                    bundle: RedlampLocalization.bundle,
                ))
            }
        }
        .font(.callout)
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .glassEffect(.regular, in: .capsule)
        .accessibilityElement(children: .combine)
    }
}
