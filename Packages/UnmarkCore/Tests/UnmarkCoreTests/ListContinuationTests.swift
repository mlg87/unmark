import Foundation
import Testing
import UnmarkCore

struct ListContinuationTests {
    /// `|` marks the caret.
    private func apply(_ marked: String) -> String? {
        let caret = (marked as NSString).range(of: "|").location
        let text = marked.replacingOccurrences(of: "|", with: "") as NSString
        guard let edit = ListContinuation.edit(in: text, caret: caret) else { return nil }
        return text.replacingCharacters(in: edit.range, with: edit.replacement)
    }

    @Test(arguments: [
        ("- a|", "- a\n- "),
        ("* a|", "* a\n* "),
        ("+ a|", "+ a\n+ "),
        ("  - nested|", "  - nested\n  - "),
        ("\t* tab|", "\t* tab\n\t* "),
        ("-   wide|", "-   wide\n-   "),
        ("> - quoted|", "> - quoted\n> - "),
        ("- [x] done|", "- [x] done\n- [ ] "),
        ("- [ ] todo|", "- [ ] todo\n- [ ] "),
        ("- a|\n- b", "- a\n- \n- b"),
        ("first\n- a|", "first\n- a\n- "),
    ])
    func continuesTheBullet(marked: String, expected: String) {
        #expect(apply(marked) == expected)
    }

    @Test func splitsTheItemAtTheCaret() {
        #expect(apply("- ab|cd") == "- ab\n- cd")
    }

    @Test(arguments: [
        ("- |", ""),
        ("  * |", ""),
        ("- [ ] |", ""),
        ("- a\n- |", "- a\n"),
        ("- a\n- |\nnext", "- a\n\nnext"),
    ])
    func endsTheListOnAnEmptyBullet(marked: String, expected: String) {
        #expect(apply(marked) == expected)
    }

    @Test(arguments: [
        "plain|",
        "-no space|",
        "1. ordered|",
        "- - -|",
        "* * *|",
        "---|",
        "> ***|",
        "|- a",
        "-| a",
        "|",
        "",
    ])
    func leavesOtherLinesToAPlainBreak(marked: String) {
        #expect(apply(marked.isEmpty ? "|" : marked) == nil)
    }

    @Test func countsUTF16() {
        #expect(apply("🎉\n- 🎉|") == "🎉\n- 🎉\n- ")
    }

    @Test func readsCarriageReturnsAsLineBreaks() {
        #expect(apply("x\r\n- a|") == "x\r\n- a\n- ")
    }
}
