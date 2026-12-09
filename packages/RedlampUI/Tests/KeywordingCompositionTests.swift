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
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 380, height: 480),
            styleMask: [.titled],
            backing: .buffered,
            defer: false,
        )
        window.isReleasedWhenClosed = false
        window.contentView = view
        defer { window.contentView = nil; window.close() }
        func find(_ root: NSView) -> NSTextField? {
            if let field = root as? NSTextField, field.accessibilityIdentifier() == "keywording.entry" {
                return field
            }
            return root.subviews.lazy.compactMap(find).first
        }
        let field = try #require(find(view))
        #expect(window.makeFirstResponder(field))
        let editor = try #require(field.currentEditor() as? NSTextView)
        field.stringValue = "人"
        editor.string = "人"
        view.controlTextDidChange(Notification(name: NSControl.textDidChangeNotification, object: field))
        editor.setMarkedText(
            "ren",
            selectedRange: NSRange(location: 3, length: 0),
            replacementRange: NSRange(location: 0, length: 1),
        )
        #expect(editor.hasMarkedText())
        let composing = editor.string
        view.controlTextDidChange(Notification(name: NSControl.textDidChangeNotification, object: field))
        let selectors = [
            #selector(NSResponder.moveUp(_:)),
            #selector(NSResponder.moveDown(_:)),
            #selector(NSResponder.insertTab(_:)),
            #selector(NSResponder.insertNewline(_:)),
            #selector(NSResponder.cancelOperation(_:)),
        ]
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

    @Test func `translated keyword set choices keep their canonical selection`() async throws {
        let folder = LibraryPanelsTests.Folder()
        defer { folder.close() }
        try await folder.open(count: 1)
        let view = KeywordingPanelView(panels: folder.panels)
        func find(_ root: NSView) -> NSPopUpButton? {
            if let popup = root as? NSPopUpButton, popup.accessibilityIdentifier() == "keywording.sets" {
                return popup
            }
            return root.subviews.lazy.compactMap(find).first
        }
        let popup = try #require(find(view))
        let path = try #require(RedlampLocalization.bundle.path(forResource: "zh-Hans", ofType: "lproj"))
        let chinese = try #require(Bundle(path: path))
        let chosen = KeywordSet.builtIn[0]
        let sameDisplay = KeywordSet(name: "户外摄影", keywords: [])
        let all = [KeywordSet.recent([]), chosen, sameDisplay]
        folder.panels.keywords?.sets = all
        KeywordingPanelView.showSets(all, active: all[0], in: popup, bundle: chinese)
        #expect(popup.itemTitles == ["最近使用的关键词", "户外摄影", "户外摄影"])
        popup.selectItem(at: 1)
        let action = try #require(popup.action)
        #expect(NSApp.sendAction(action, to: popup.target, from: popup))
        #expect(folder.panels.activeSet?.name == chosen.name)
        try await folder.written()
        popup.selectItem(at: 2)
        #expect(NSApp.sendAction(action, to: popup.target, from: popup))
        #expect(folder.panels.activeSet?.name == sameDisplay.name)
        try await folder.written()
    }

    @Test func `custom and modified keyword sets keep their names`() throws {
        let path = try #require(RedlampLocalization.bundle.path(forResource: "zh-Hans", ofType: "lproj"))
        let chinese = try #require(Bundle(path: path))
        for original in KeywordSet.builtIn {
            let sameName = KeywordSet(name: original.name, keywords: [])
            var modified = original
            modified.keywords[0] = KeywordPath("My keyword")
            #expect(KeywordingPanelView.displayName(sameName, bundle: chinese) == original.name)
            #expect(KeywordingPanelView.displayName(modified, bundle: chinese) == original.name)
        }
        let custom = KeywordSet(name: "我的关键词集", keywords: [])
        #expect(KeywordingPanelView.displayName(custom, bundle: chinese) == custom.name)
    }
}
