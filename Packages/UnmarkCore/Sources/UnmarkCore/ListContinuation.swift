import Foundation

/// What Return does on a bullet-list line in the Source (#267). On `- a`, `* a`, or `+ a` it starts the next line with
/// the same indent, blockquote markers, bullet, and spacing, plus an unticked `[ ] ` on a task item. On a bullet with
/// nothing after it, it ends the list: it clears the bullet and breaks no line. Offsets count UTF-16 code units, as
/// NSString and NSTextView do.
public enum ListContinuation {
    public struct Edit: Equatable, Sendable {
        /// The range of the text to replace.
        public let range: NSRange
        public let replacement: String

        public init(range: NSRange, replacement: String) {
            self.range = range
            self.replacement = replacement
        }
    }

    /// The edit Return makes with the caret at `caret` in `text`. Nil for a plain line break: the line isn't a bullet
    /// item, it's a thematic break such as `- - -`, or the caret is inside the bullet's prefix. The caller rules out
    /// lines in fenced code and front matter, which only the lines above them can tell apart.
    public static func edit(in text: NSString, caret: Int) -> Edit? {
        let line = lineRange(in: text, at: caret)
        let lineText = text.substring(with: line)
        guard thematicBreak.firstMatch(in: lineText, range: NSRange(location: 0, length: line.length)) == nil,
            let match = bulletPrefix.firstMatch(
                in: lineText, options: .anchored, range: NSRange(location: 0, length: line.length))
        else { return nil }
        let prefixEnd = line.location + match.range.length
        guard caret >= prefixEnd else { return nil }
        let prefix = lineText as NSString
        let content = prefix.substring(from: match.range.length)
        if content.allSatisfy({ $0 == " " || $0 == "\t" }) {
            return Edit(range: line, replacement: "")
        }
        let isTask = match.range(at: 4).location != NSNotFound
        let continued =
            prefix.substring(with: match.range(at: 1)) + prefix.substring(with: match.range(at: 2))
            + prefix.substring(with: match.range(at: 3)) + (isTask ? "[ ] " : "")
        return Edit(range: NSRange(location: caret, length: 0), replacement: "\n" + continued)
    }

    /// Indent and blockquote markers, the bullet, the spacing after it, and a task's box with the spacing after that.
    private static let bulletPrefix = try! NSRegularExpression(  // swiftlint:disable:this force_try
        pattern: #"([ \t]*(?:>[ \t]?)*[ \t]*)([-*+])([ \t]+)(\[[ xX]\][ \t]+)?"#)

    /// Three or more of the same `-`, `*`, or `_`, spaced or not, after any blockquote markers, and nothing else.
    private static let thematicBreak = try! NSRegularExpression(  // swiftlint:disable:this force_try
        pattern: #"^[ \t]*(?:>[ \t]?)*[ \t]*([-*_])(?:[ \t]*\1){2,}[ \t]*$"#)

    /// The line `location` is on, without its line break.
    private static func lineRange(in text: NSString, at location: Int) -> NSRange {
        var start = min(location, text.length)
        while start > 0, !isLineBreak(text.character(at: start - 1)) {
            start -= 1
        }
        var end = min(location, text.length)
        while end < text.length, !isLineBreak(text.character(at: end)) {
            end += 1
        }
        return NSRange(location: start, length: end - start)
    }

    private static func isLineBreak(_ unit: unichar) -> Bool {
        unit == 0x0A || unit == 0x0D
    }
}
