import AppKit
import SwiftUI
import Testing
@testable import RedlampUI

@MainActor
struct PaletteCompositionTests {
    @Test func `candidate navigation stays with the input method until composition ends`() {
        var commands = 0
        let field = PaletteQueryField(
            text: "",
            placeholder: "",
            textColor: .labelColor,
            placeholderColor: .placeholderTextColor,
            colorScheme: .light,
            revision: 0,
            selectsAll: false,
            onChange: { _ in },
            onKey: { _ in
                commands += 1
                return true
            },
        )
        let coordinator = field.makeCoordinator()
        let control = NSTextField()
        let editor = NSTextView()
        editor.setMarkedText(
            "zhong",
            selectedRange: NSRange(location: 5, length: 0),
            replacementRange: NSRange(location: NSNotFound, length: 0),
        )
        #expect(editor.hasMarkedText())
        let selectors = [
            #selector(NSResponder.moveUp(_:)),
            #selector(NSResponder.moveDown(_:)),
            #selector(NSResponder.insertNewline(_:)),
            #selector(NSResponder.cancelOperation(_:)),
        ]
        for selector in selectors {
            #expect(!coordinator.control(control, textView: editor, doCommandBy: selector))
        }
        #expect(commands == 0)
        editor.unmarkText()
        #expect(coordinator.control(control, textView: editor, doCommandBy: #selector(NSResponder.insertNewline(_:))))
        #expect(commands == 1)
    }
}
