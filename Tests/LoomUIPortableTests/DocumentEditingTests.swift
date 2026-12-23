import XCTest
@testable import LoomUI

final class DocumentEditingTests: XCTestCase {
    private final class Editor: LoomDocumentEditing {
        enum Edit: Equatable {
            case insert(String, NSRange)
            case mark(String, NSRange, NSRange)
        }

        var selection = NSRange(location: 9, length: 2)
        var markedRange = NSRange(location: 3, length: 0)
        var edits: [Edit] = []
        var point: CGPoint?

        func insert(_ text: String, replacing range: NSRange) {
            edits.append(.insert(text, range))
        }

        func mark(_ text: String, selecting selection: NSRange, replacing range: NSRange) {
            edits.append(.mark(text, selection, range))
        }

        func unmark() {
            markedRange = NSRange(location: NSNotFound, length: 0)
        }

        func index(at point: CGPoint) -> Int {
            self.point = point
            return 7
        }
    }

    func testCompositionPreservesUTF16RangesAndCommitSentinel() {
        let editor = Editor()
        let input = LoomDocumentInput(editor: editor)
        let selection = NSRange(location: 2, length: 1)
        let replacement = NSRange(location: 5, length: 4)
        let current = NSRange(location: NSNotFound, length: 0)
        input.mark(NSAttributedString(string: "🌱か"), selecting: selection, replacing: replacement)
        input.insert("🌱花", replacing: current)
        XCTAssertEqual(editor.edits, [.mark("🌱か", selection, replacement), .insert("🌱花", current)])
    }

    func testEmptyStringsAreEditsButUnsupportedValuesAreIgnored() {
        let editor = Editor()
        let input = LoomDocumentInput(editor: editor)
        let range = editor.selection
        input.mark(42, selecting: range, replacing: range)
        input.insert(["x"], replacing: range)
        input.mark("", selecting: range, replacing: range)
        input.insert(NSAttributedString(string: ""), replacing: range)
        XCTAssertEqual(editor.edits, [.mark("", range, range), .insert("", range)])
    }

    func testZeroLengthMarkIsPresentUntilUnmarked() {
        let editor = Editor()
        let input = LoomDocumentInput(editor: editor)
        XCTAssertTrue(input.hasMarkedText)
        XCTAssertEqual(input.markedRange, editor.markedRange)
        editor.unmark()
        XCTAssertFalse(input.hasMarkedText)
        XCTAssertEqual(input.selection, editor.selection)
    }

    func testMissingEditorSkipsConversion() {
        let input = LoomDocumentInput(editor: nil)
        let missing = NSRange(location: NSNotFound, length: 0)
        XCTAssertEqual(input.selection, missing)
        XCTAssertEqual(input.markedRange, missing)
        XCTAssertFalse(input.hasMarkedText)
        XCTAssertEqual(input.characterIndex {
            XCTFail("No editor to hit test")
            return .zero
        }, NSNotFound)
    }

    func testCharacterIndexUsesSelectionOnlyWhenConversionIsUnavailable() {
        let editor = Editor()
        let input = LoomDocumentInput(editor: editor)
        XCTAssertEqual(input.characterIndex { nil }, editor.selection.location)
        XCTAssertNil(editor.point)
        let point = CGPoint(x: 4.5, y: -3)
        XCTAssertEqual(input.characterIndex { point }, 7)
        XCTAssertEqual(editor.point, point)
    }
}
