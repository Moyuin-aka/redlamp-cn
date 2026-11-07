import RedlampDesign
import SwiftUI

/// Review, once the catalog is read and before anything is written: the headline counts, the root folders and where
/// each is, a bar for each field that comes across, the edits, and what stays behind.
struct LightroomImportReviewView: View {
    let screen: LightroomImportScreen
    let actions: LightroomImportActions

    var body: some View {
        if let review = screen.review {
            LightroomSection(String(localized: "At a glance", table: "LibraryUI", bundle: RedlampLocalization.bundle)) {
                HStack(alignment: .top, spacing: 10) {
                    ForEach(Array(review.headline.enumerated()), id: \.offset) { _, item in
                        LightroomFigure(figure: item.figure, label: item.label)
                    }
                }
            }
            .fixedSize(horizontal: false, vertical: true)
            roots(review)
            HStack(alignment: .top, spacing: 10) {
                fields(review)
                VStack(spacing: 10) {
                    if let edits = review.edits {
                        LightroomSection(String(
                            localized: "Edits",
                            table: "LibraryUI",
                            bundle: RedlampLocalization.bundle,
                        )) {
                            EditsBar(edits: edits)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                    }
                    left(review)
                }
                .frame(width: 220)
            }
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("lightroom.report")
        }
    }

    private func roots(_ review: LightroomImportScreen.Review) -> some View {
        LightroomSection(String(localized: "Root folders", table: "LibraryUI", bundle: RedlampLocalization.bundle)) {
            Grid(alignment: .leading, horizontalSpacing: 10, verticalSpacing: 4) {
                ForEach(Array(review.roots.enumerated()), id: \.element.id) { place, root in
                    GridRow {
                        Text(root.place)
                            .font(Typography.label.font)
                            .foregroundStyle(Theme.value)
                            .lineLimit(1)
                            .truncationMode(.middle)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .help(root.place)
                        Text(root.stateText)
                            .font(Typography.label.font)
                            .foregroundStyle(root.action == nil ? Theme.secondaryLabel : Theme.label)
                            .lineLimit(1)
                            .help(root.stateText)
                        if let action = root.action {
                            LightroomButton(title: action.title, identifier: "lightroom.locate.\(place)") {
                                actions.root(root.id, action)
                            }
                            .fixedSize()
                            .gridColumnAlignment(.trailing)
                        } else {
                            Color.clear.frame(width: 1, height: 1)
                        }
                    }
                }
            }
            .accessibilityElement(children: .contain)
            .accessibilityIdentifier("lightroom.roots")
            if let disks = review.disks {
                Text(disks)
                    .font(Typography.caption.font)
                    .foregroundStyle(Theme.secondaryLabel)
                    .padding(.top, 2)
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private func fields(_ review: LightroomImportScreen.Review) -> some View {
        LightroomSection(String(
            localized: "What comes across",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        )) {
            if review.fields.isEmpty {
                Text(String(
                    localized: "No ratings, labels, keywords or collections for the photos the library has.",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ))
                .font(Typography.label.font)
                .foregroundStyle(Theme.secondaryLabel)
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(review.fields, id: \.name) { field in
                    FieldBar(
                        name: field.name, count: field.count, replacing: field.replacing, scale: review.fieldsCounted,
                        figures: field.figures, accessibilityValue: field.accessibilityValue,
                    )
                }
            }
            ForEach([review.lists, review.fieldsNote].compactMap(\.self), id: \.self) { note in
                Text(note)
                    .font(Typography.caption.font)
                    .foregroundStyle(Theme.secondaryLabel)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    private func left(_ review: LightroomImportScreen.Review) -> some View {
        LightroomSection(String(localized: "Stays behind", table: "LibraryUI", bundle: RedlampLocalization.bundle)) {
            if review.left.isEmpty {
                Text(String(
                    localized: "Nothing: everything the catalog holds comes across.",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ))
                .font(Typography.label.font)
                .foregroundStyle(Theme.secondaryLabel)
            } else {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(review.left.prefix(4), id: \.self) { item in
                        Text(item.line)
                            .font(Typography.label.font)
                            .foregroundStyle(Theme.label)
                            .fixedSize(horizontal: false, vertical: true)
                            .help(item.why)
                    }
                    Text(review.left.count > 4 ? String(
                        localized: "And \(review.left.count - 4) more; why, for each, in Details",
                        table: "LibraryUI",
                        bundle: RedlampLocalization.bundle,
                    )
                        : String(
                            localized: "Why, for each, in Details",
                            table: "LibraryUI",
                            bundle: RedlampLocalization.bundle,
                        ))
                        .font(Typography.caption.font)
                        .foregroundStyle(Theme.secondaryLabel)
                }
            }
        }
    }
}

/// Step 9's Edits section as one bar: edits that convert fully, with approximations, and with settings left out.
struct EditsBar: View {
    let edits: LightroomImportScreen.Edits

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ShareBar(shares: [
                ShareBar.Share(id: "fully", count: edits.fully, color: Theme.value),
                ShareBar.Share(id: "approximated", count: edits.approximated, color: Theme.trackFill),
                ShareBar.Share(id: "left out", count: edits.leftOut, color: Theme.track),
            ])
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(String(localized: "Edits", table: "LibraryUI", bundle: RedlampLocalization.bundle))
            .accessibilityValue(edits.summary)
            Text(edits.summary)
                .font(Typography.caption.font)
                .foregroundStyle(Theme.secondaryLabel)
                .fixedSize(horizontal: false, vertical: true)
                .accessibilityHidden(true)
        }
    }
}
