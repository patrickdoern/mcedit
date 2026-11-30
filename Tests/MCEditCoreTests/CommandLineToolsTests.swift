import Foundation
import Testing
@testable import MCEditCore

@Suite struct CommandLineToolsTests {
    private let root = NSTemporaryDirectory() + "mcedit-tests-" + UUID().uuidString
    private var scripts: String { root + "/scripts" }
    private var home: String { root + "/home" }

    private func tools(appPath: String = "/Applications/Moonlight Edit.app") throws -> CommandLineTools {
        try FileManager.default.createDirectory(atPath: scripts, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(atPath: home, withIntermediateDirectories: true)
        for name in CommandLineTools.names {
            try "#!/bin/zsh\napp=\"/Applications/Moonlight Edit.app\"\nexec open \"moonlight-edit://\(name)\"\n".write(toFile: scripts + "/" + name, atomically: true, encoding: .utf8)
        }
        return CommandLineTools(scripts: scripts, appPath: appPath, home: home)
    }

    @Test func installsExecutableScriptWithActualAppPath() throws {
        let tools = try tools(appPath: "/Users/me/Apps/It's Moonlight Edit.app")
        #expect(try tools.install() == .init(installed: ["mcedit"], skipped: []))
        let mcedit = try String(contentsOfFile: home + "/.local/bin/mcedit", encoding: .utf8)
        #expect(mcedit == "#!/bin/zsh\napp='/Users/me/Apps/It'\\''s Moonlight Edit.app'\nexec open \"moonlight-edit://mcedit\"\n")
        let attributes = try FileManager.default.attributesOfItem(atPath: home + "/.local/bin/mcedit")
        #expect((attributes[.posixPermissions] as? Int) == 0o755)
    }

    @Test func replacesCommanderMcedit() throws {
        let tools = try tools()
        try FileManager.default.createDirectory(atPath: tools.directory, withIntermediateDirectories: true)
        try "exec open \"moonlight-commander://edit\"\n".write(toFile: tools.directory + "/mcedit", atomically: true, encoding: .utf8)
        #expect(try tools.install() == .init(installed: ["mcedit"], skipped: []))
        #expect(try String(contentsOfFile: tools.directory + "/mcedit", encoding: .utf8).contains("moonlight-edit://"))
    }

    @Test func keepsForeignMcedit() throws {
        let tools = try tools()
        try FileManager.default.createDirectory(atPath: tools.directory, withIntermediateDirectories: true)
        try "#!/bin/sh\nexec vim \"$@\"\n".write(toFile: tools.directory + "/mcedit", atomically: true, encoding: .utf8)
        #expect(try tools.install() == .init(installed: [], skipped: ["mcedit"]))
        #expect(try String(contentsOfFile: tools.directory + "/mcedit", encoding: .utf8) == "#!/bin/sh\nexec vim \"$@\"\n")
    }

    @Test func detectsAndAddsPathEntry() throws {
        let tools = try tools()
        try "alias ll='ls -l'".write(toFile: home + "/.zshrc", atomically: true, encoding: .utf8)
        #expect(!tools.isOnPath)
        try tools.addToPath()
        #expect(tools.isOnPath)
        #expect(try String(contentsOfFile: home + "/.zshrc", encoding: .utf8) == "alias ll='ls -l'\nexport PATH=\"$HOME/.local/bin:$PATH\"\n")
    }

    @Test func createsShellFileWhenMissing() throws {
        let tools = try tools()
        try tools.addToPath()
        #expect(try String(contentsOfFile: home + "/.zshrc", encoding: .utf8) == "export PATH=\"$HOME/.local/bin:$PATH\"\n")
    }
}
