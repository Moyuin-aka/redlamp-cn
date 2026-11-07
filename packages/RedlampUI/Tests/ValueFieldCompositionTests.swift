import AppKit
import RedlampDesign
import RedlampEngineAPI
import Testing

@MainActor
struct ValueFieldCompositionTests {
    @Test func `marked text neither steps nor commits a numeric field`() throws {
        let field = ValueFieldView(spec: ParameterID.contrast.spec, value: 10)
        let window = NSWindow(
            contentRect: CGRect(x: 0, y: 0, width: 120, height: 30),
            styleMask: [.titled],
            backing: .buffered,
            defer: false,
        )
        window.isReleasedWhenClosed = false
        window.contentView = field
        defer { window.contentView = nil; window.close() }
        var commits: [Double] = []
        field.onCommit = { commits.append($0) }
        func mouse(_ type: NSEvent.EventType) throws -> NSEvent {
            try #require(NSEvent.mouseEvent(
                with: type,
                location: CGPoint(x: 90, y: 12),
                modifierFlags: [],
                timestamp: 0,
                windowNumber: window.windowNumber,
                context: nil,
                eventNumber: 0,
                clickCount: 1,
                pressure: 1,
            ))
        }
        try field.mouseDown(with: mouse(.leftMouseDown))
        try field.mouseUp(with: mouse(.leftMouseUp))
        let input = try #require(field.subviews.compactMap { $0 as? NSTextField }.first)
        let editor = try #require(input.currentEditor() as? NSTextView)
        editor.setMarkedText(
            "shi",
            selectedRange: NSRange(location: 3, length: 0),
            replacementRange: NSRange(location: NSNotFound, length: 0),
        )
        #expect(editor.hasMarkedText())
        let composing = editor.string
        for selector in [
            #selector(NSResponder.moveUp(_:)),
            #selector(NSResponder.moveDown(_:)),
            #selector(NSResponder.insertNewline(_:)),
            #selector(NSResponder.cancelOperation(_:)),
        ] {
            #expect(!field.control(input, textView: editor, doCommandBy: selector))
        }
        field.value = 50
        #expect(editor.string == composing)
        #expect(commits.isEmpty)
        editor.unmarkText()
        input.stringValue = "10"
        editor.string = "10"
        #expect(field.control(input, textView: editor, doCommandBy: #selector(NSResponder.moveUp(_:))))
        #expect(commits == [11])
    }
}
