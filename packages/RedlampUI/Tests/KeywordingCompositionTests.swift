import AppKit
import Foundation
import RedlampLibrary
import Testing
@testable import RedlampUI

@MainActor
struct KeywordingCompositionTests {
    @Test func `keyword candidates stay with the input method until composition ends`() async throws {
        let folder = LibraryPanelsTests.Folder()
        defer { folder.close() }
        try await folder.open(count: 2, keywords: [0: ["人物"]])
        try await folder.select([1])
        let view = KeywordingPanelView(panels: folder.panels)
        let window = NSWindow(contentRect: CGRect(x: 0, y: 0, width: 380, height: 480), styleMask: [.titled], backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.contentView = view
        defer { window.contentView = nil; window.close() }
        func find(_ root: NSView) -> NSTextField? {
            if let field = root as? NSTextField, field.accessibilityIdentifier() == "keywording.entry" { return field }
            return root.subviews.lazy.compactMap(find).first
        }
        let field = try #require(find(view))
        #expect(window.makeFirstResponder(field))
        let editor = try #require(field.currentEditor() as? NSTextView)
        field.stringValue = "人"
        editor.string = "人"
        view.controlTextDidChange(Notification(name: NSControl.textDidChangeNotification, object: field))
        editor.setMarkedText("ren", selectedRange: NSRange(location: 3, length: 0), replacementRange: NSRange(location: 0, length: 1))
        #expect(editor.hasMarkedText())
        let composing = editor.string
        view.controlTextDidChange(Notification(name: NSControl.textDidChangeNotification, object: field))
        let selectors = [#selector(NSResponder.moveUp(_:)), #selector(NSResponder.moveDown(_:)), #selector(NSResponder.insertTab(_:)), #selector(NSResponder.insertNewline(_:)), #selector(NSResponder.cancelOperation(_:))]
        for selector in selectors {
            #expect(!view.control(field, textView: editor, doCommandBy: selector))
        }
        #expect(editor.hasMarkedText())
        #expect(editor.string == composing)
        #expect(folder.keywords(1).isEmpty)
        #expect(folder.keywords(0) == ["人物"])
        editor.unmarkText()
        field.stringValue = "人像"
        editor.string = "人像"
        #expect(view.control(field, textView: editor, doCommandBy: #selector(NSResponder.insertNewline(_:))))
        #expect(field.stringValue.isEmpty)
        try await folder.written()
        #expect(folder.keywords(1) == ["人像"])
        #expect(folder.keywords(0) == ["人物"])
    }
}
