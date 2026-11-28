import Foundation
import Testing
@testable import MCEditCore

@Suite struct HexDumpTests {
    @Test func rendersOffsetsBytesAndAscii() {
        let text = HexDump.render(Data("Hello, hex dump!\n\u{0}".utf8))
        let lines = text.split(separator: "\n").map(String.init)
        #expect(lines[0] == "00000000  48 65 6c 6c 6f 2c 20 68  65 78 20 64 75 6d 70 21  |Hello, hex dump!|")
        #expect(lines[1].hasPrefix("00000010  0a 00 "))
        #expect(lines[1].hasSuffix("|..|"))
    }

    @Test func truncatesLargeInput() {
        #expect(HexDump.render(Data(repeating: 0x41, count: 100), limit: 32).contains("gekürzt: 32 von 100"))
    }
}

@Suite struct SyntaxHighlightingTests {
    private func kinds(_ text: String, _ language: String) -> [(String, TokenKind)] {
        let string = text as NSString
        return SyntaxHighlighter.tokens(in: text, language: language).map { (string.substring(with: $0.range), $0.kind) }
    }

    @Test func detectsLanguages() {
        #expect(SyntaxHighlighter.languageName(forFile: "main.swift", firstLine: "") == "swift")
        #expect(SyntaxHighlighter.languageName(forFile: "run", firstLine: "#!/usr/bin/env python3") == "python")
        #expect(SyntaxHighlighter.languageName(forFile: "notes.txt", firstLine: "") == nil)
    }

    @Test func commentMarkersInsideStringsStayStrings() {
        let tokens = kinds(#"let url = "http://x" // note"#, "swift")
        #expect(tokens.contains { $0.0 == #""http://x""# && $0.1 == .string })
        #expect(tokens.contains { $0.0 == "// note" && $0.1 == .comment })
        #expect(tokens.contains { $0.0 == "let" && $0.1 == .keyword })
    }

    @Test func marksDiffAdditionsAndDeletions() {
        let tokens = kinds("--- a\n+++ b\n@@ -1 +1 @@\n-alt\n+neu\n gleich\n", "diff")
        #expect(tokens.contains { $0.0 == "-alt" && $0.1 == .deletion })
        #expect(tokens.contains { $0.0 == "+neu" && $0.1 == .addition })
        #expect(tokens.contains { $0.0 == "@@ -1 +1 @@" && $0.1 == .property })
        #expect(tokens.contains { $0.0 == "+++ b" && $0.1 == .keyword })
        #expect(SyntaxHighlighter.languageName(forFile: "x.patch", firstLine: "") == "diff")
    }

    @Test func highlightsJsonKeysAndNumbers() {
        let tokens = kinds(#"{"name": "x", "count": 42}"#, "json")
        #expect(tokens.contains { $0.0 == #""name""# && $0.1 == .property })
        #expect(tokens.contains { $0.0 == "42" && $0.1 == .number })
    }

    @Test func unterminatedBlockCommentRunsToEnd() {
        #expect(kinds("a /* open\nstill", "c").contains { $0.1 == .comment && $0.0.hasSuffix("still") })
    }
}
