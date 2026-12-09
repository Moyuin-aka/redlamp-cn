import AppKit
import RedlampLibrary

/// A source's summary in words (LIB-23, LIB-41): its photos and picks, how many of them are files that can't be read
/// (LIB-40), the days they were taken on, its cameras and lenses with how many photos each has, its ISO, shutter and
/// aperture ranges, and its pairs and stacks.
@_spi(Harness) public enum SourceSummaryText {
    /// The most cameras or lenses named; the rest are counted.
    static let named = 6

    public static func lines(_ summary: SourceSummary, unreadable: Int = 0) -> [String] {
        let photos = count(summary.photos, "photo")
        var lines = [summary.picks > 0
            ? String(
                localized: "\(photos), \(count(summary.picks, "pick"))",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : photos]
        if unreadable > 0 {
            lines.append(String(
                localized: "\(count(unreadable, "file")) can't be read",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ))
        }
        if let first = summary.firstDay.flatMap(day), let last = summary.lastDay.flatMap(day) {
            let taken = summary.days == 1
                ? String(localized: "Taken on \(first)", table: "LibraryUI", bundle: RedlampLocalization.bundle)
                : String(
                    localized: "Taken over \(String(summary.days)) days, from \(first) to \(last)",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                )
            let undated = summary.undated > 0
                ? String(
                    localized: "; \(count(summary.undated, "photo")) without a capture time",
                    table: "LibraryUI",
                    bundle: RedlampLocalization.bundle,
                ) : ""
            lines.append(taken + undated)
        } else if summary.photos > 0 {
            lines.append(String(localized: "No capture times", table: "LibraryUI", bundle: RedlampLocalization.bundle))
        }
        for (title, values, none) in [
            (
                String(localized: "Cameras", table: "LibraryUI", bundle: RedlampLocalization.bundle),
                summary.cameras,
                String(localized: "no camera", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            ),
            (
                String(localized: "Lenses", table: "LibraryUI", bundle: RedlampLocalization.bundle),
                summary.lenses,
                String(localized: "no lens", table: "LibraryUI", bundle: RedlampLocalization.bundle),
            ),
        ] where !values.isEmpty {
            let shown = values.prefix(named).map { "\($0.name ?? none) (\($0.count.formatted()))" }
            let more = values.count > named ? String(
                localized: ", and \(String(values.count - named)) more",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ) : ""
            lines.append(String(
                localized: "\(title): \(shown.joined(separator: ", "))\(more)",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ))
        }
        let settings = [
            summary.iso.map { "ISO " + range($0) { String(Int($0)) } },
            summary.shutter.map { range($0, shutter) },
            summary.aperture.map { range($0) { "f/" + number($0) } },
        ].compactMap(\.self)
        if !settings.isEmpty {
            lines.append(settings.joined(separator: " · "))
        }
        let stacks = [
            (Stack.Kind.pair, "raw and JPEG pair"), (.burst, "burst"), (.manual, "manual stack"),
            (.focus, "focus-stack suggestion"),
        ].compactMap { kind, name in summary.stacks[kind].map { count($0, name) } }
        lines.append(stacks.isEmpty
            ? String(localized: "No pairs or stacks", table: "LibraryUI", bundle: RedlampLocalization.bundle)
            : String(
                localized: "Stacks: \(stacks.joined(separator: ", "))",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            ))
        return lines
    }

    /// A day the summary names, as the Mac writes dates: `14 June 2025`.
    public static func day(_ date: QueryDate) -> String? {
        guard case let .day(year, month, day) = date else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        guard let date = calendar.date(from: DateComponents(year: year, month: month, day: day)) else { return nil }
        var style = Date.FormatStyle.dateTime.day().month(.wide).year()
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    /// `1/8000 s`, `30 s`.
    static func shutter(_ seconds: Double) -> String {
        if seconds > 0, seconds < 1 {
            let denominator = (1 / seconds).rounded()
            if abs(1 / denominator - seconds) < seconds * 0.01 {
                return "1/\(Int(denominator)) s"
            }
        }
        return number(seconds) + " s"
    }

    /// Whole numbers without a point, others to a tenth.
    static func number(_ value: Double) -> String {
        value == value.rounded() ? String(Int(value)) : String(format: "%.1f", value)
    }

    private static func range(_ range: ClosedRange<Double>, _ text: (Double) -> String) -> String {
        range.lowerBound == range.upperBound ? text(range.lowerBound)
            : String(
                localized: "\(text(range.lowerBound)) to \(text(range.upperBound))",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )
    }

    private static func count(_ value: Int, _ noun: String) -> String {
        RedlampLocalization.libraryCount(value, noun)
    }
}

/// A source's summary beside its row in the left panel, worked out as it opens: its name, its photos and picks, then
/// the rest smaller in the secondary label colour, as the Mac's info popovers set them (LIB-45).
@MainActor
@_spi(Harness) public enum SourceSummaryPopover {
    private static var current: NSPopover?
    /// How wide its lines grow before they wrap.
    static let width: CGFloat = 300

    /// What the summary shown says, its title first; empty while none is shown.
    @_spi(Harness) public static var shownLines: [String] {
        guard let current, current.isShown, let stack = current.contentViewController?.view as? NSStackView else {
            return []
        }
        return stack.arrangedSubviews.compactMap { ($0 as? NSTextField)?.stringValue }
    }

    /// Shows `title`'s summary beside `view`, "Counting…" until `summary` is worked out, with how many of its files
    /// `unreadable` finds can't be read.
    static func show(
        _ title: String, relativeTo view: NSView, summary: @escaping @MainActor () async -> SourceSummary?,
        unreadable: @escaping @MainActor () async -> Int? = { nil },
    ) {
        current?.close()
        let heading = NSTextField(labelWithString: title)
        heading.font = .boldSystemFont(ofSize: NSFont.systemFontSize)
        heading.setAccessibilityIdentifier("summary.title")
        let counting = NSTextField(labelWithString: String(
            localized: "Counting…",
            table: "LibraryUI",
            bundle: RedlampLocalization.bundle,
        ))
        counting.textColor = .secondaryLabelColor
        let stack = NSStackView(views: [heading, counting])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 3
        stack.setCustomSpacing(6, after: heading)
        stack.edgeInsets = NSEdgeInsets(top: 14, left: 16, bottom: 14, right: 16)
        stack.setAccessibilityIdentifier("summary")
        let controller = NSViewController()
        controller.view = stack
        let popover = NSPopover()
        popover.behavior = .transient
        popover.contentViewController = controller
        popover.show(relativeTo: view.bounds, of: view, preferredEdge: .maxX)
        current = popover
        Task {
            let found = await summary()
            let unreadable = await unreadable() ?? 0
            guard current === popover else { return }
            stack.removeArrangedSubview(counting)
            counting.removeFromSuperview()
            let lines = found.map { SourceSummaryText.lines($0, unreadable: unreadable) } ?? [String(
                localized: "The library isn't open",
                table: "LibraryUI",
                bundle: RedlampLocalization.bundle,
            )]
            for (place, line) in lines.enumerated() {
                let label = NSTextField(wrappingLabelWithString: line)
                label.preferredMaxLayoutWidth = width
                label.isSelectable = true
                if place > 0 {
                    label.font = .systemFont(ofSize: NSFont.smallSystemFontSize)
                    label.textColor = .secondaryLabelColor
                }
                label.setAccessibilityIdentifier("summary.line.\(place)")
                stack.addArrangedSubview(label)
            }
            if lines.count > 1, let first = stack.arrangedSubviews.dropFirst().first {
                stack.setCustomSpacing(6, after: first)
            }
            popover.contentSize = stack.fittingSize
        }
    }

    /// Closes the summary shown.
    @_spi(Harness) public static func close() {
        current?.close()
        current = nil
    }
}
