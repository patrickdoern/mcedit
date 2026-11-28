import Foundation
import Testing
@testable import MCEditCore

@Suite struct TextFileTests {
    private func makeSandbox() throws -> String {
        let path = NSTemporaryDirectory() + "mcedit-tests-" + UUID().uuidString
        try FileManager.default.createDirectory(atPath: path, withIntermediateDirectories: true)
        return URL(fileURLWithPath: path).resolvingSymlinksInPath().path
    }

    private func permissions(_ path: String) throws -> UInt16 {
        try #require((FileManager.default.attributesOfItem(atPath: path)[.posixPermissions] as? NSNumber)?.uint16Value)
    }

    @Test func decodesUtf8AndFallsBackToLatin1() {
        #expect(TextFile.decode(Data("Grüße".utf8)) == ("Grüße", .utf8))
        #expect(TextFile.decode(Data([0x47, 0x72, 0xFC, 0xDF, 0x65])) == ("Grüße", .isoLatin1))
    }

    @Test func createsNewFileWithGivenPermissions() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(atPath: sandbox) }
        let path = sandbox + "/neu.sh"
        try TextFile.write(Data("echo".utf8), to: path, permissions: 0o755)
        #expect(try TextFile.read(path).data == Data("echo".utf8))
        #expect(try permissions(path) == 0o755)
    }

    @Test func replacingKeepsPermissionsOfExistingFile() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(atPath: sandbox) }
        let path = sandbox + "/skript.sh"
        try TextFile.write(Data("alt".utf8), to: path, permissions: 0o700)
        try TextFile.write(Data("neu".utf8), to: path, permissions: 0o644)
        #expect(try TextFile.read(path) == (Data("neu".utf8), 0o700))
    }

    @Test func writesThroughSymlinkWithoutReplacingIt() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(atPath: sandbox) }
        let target = sandbox + "/ziel.txt"
        let link = sandbox + "/link.txt"
        try TextFile.write(Data("alt".utf8), to: target, permissions: 0o644)
        try FileManager.default.createSymbolicLink(atPath: link, withDestinationPath: target)
        try TextFile.write(Data("neu".utf8), to: link, permissions: 0o644)
        #expect(try FileManager.default.destinationOfSymbolicLink(atPath: link) == target)
        #expect(try TextFile.read(target).data == Data("neu".utf8))
    }

    @Test func refusesToReadFolder() throws {
        let sandbox = try makeSandbox()
        defer { try? FileManager.default.removeItem(atPath: sandbox) }
        #expect(throws: FileError.self) { try TextFile.read(sandbox) }
    }
}

@Suite struct PosixPathTests {
    @Test func resolvesRelativeHomeAndAbsolutePaths() {
        #expect(PosixPath.resolve("b.txt", relativeTo: "/a", home: "/Users/x") == "/a/b.txt")
        #expect(PosixPath.resolve("../c.txt", relativeTo: "/a/b", home: "/Users/x") == "/a/c.txt")
        #expect(PosixPath.resolve("~/d.txt", relativeTo: "/a", home: "/Users/x") == "/Users/x/d.txt")
        #expect(PosixPath.resolve("/e.txt", relativeTo: "/a", home: "/Users/x") == "/e.txt")
    }
}
