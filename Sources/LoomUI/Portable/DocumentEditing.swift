import Foundation

public protocol LoomDocumentEditing: AnyObject {
    var selection: NSRange { get }
    var markedRange: NSRange { get }
    func insert(_ text: String, replacing range: NSRange)
    func mark(_ text: String, selecting selection: NSRange, replacing range: NSRange)
    func unmark()
    func index(at point: CGPoint) -> Int
}

struct LoomDocumentInput {
    let editor: LoomDocumentEditing?

    private static let missing = NSRange(location: NSNotFound, length: 0)

    var selection: NSRange { editor?.selection ?? Self.missing }
    var markedRange: NSRange { editor?.markedRange ?? Self.missing }
    var hasMarkedText: Bool { markedRange.location != NSNotFound }

    func insert(_ value: Any, replacing range: NSRange) {
        guard let text = Self.text(value) else { return }
        editor?.insert(text, replacing: range)
    }

    func mark(_ value: Any, selecting selection: NSRange, replacing range: NSRange) {
        guard let text = Self.text(value) else { return }
        editor?.mark(text, selecting: selection, replacing: range)
    }

    func characterIndex(localPoint: () -> CGPoint?) -> Int {
        guard let editor else { return NSNotFound }
        guard let point = localPoint() else { return editor.selection.location }
        return editor.index(at: point)
    }

    private static func text(_ value: Any) -> String? {
        (value as? String) ?? (value as? NSAttributedString)?.string
    }
}
