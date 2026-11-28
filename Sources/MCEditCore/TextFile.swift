import Foundation

public struct FileError: LocalizedError {
    public let message: String

    public init(_ message: String) { self.message = message }

    public var errorDescription: String? { message }
}

public enum TextFile {
    public static let defaultPermissions: UInt16 = 0o644

    public static func decode(_ data: Data) -> (String, String.Encoding) {
        if let text = String(data: data, encoding: .utf8) { return (text, .utf8) }
        return (String(data.map { Character(UnicodeScalar($0)) }), .isoLatin1)
    }

    public static func read(_ path: String) throws -> (data: Data, permissions: UInt16) {
        let attributes = try FileManager.default.attributesOfItem(atPath: path)
        guard attributes[.type] as? FileAttributeType != .typeDirectory else { throw FileError(localized("%@ ist ein Ordner", path as NSString)) }
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        return (data, (attributes[.posixPermissions] as? NSNumber)?.uint16Value ?? defaultPermissions)
    }

    public static func write(_ data: Data, to path: String, permissions: UInt16) throws {
        let target = URL(fileURLWithPath: path).resolvingSymlinksInPath()
        guard FileManager.default.fileExists(atPath: target.path) else {
            try data.write(to: target)
            try FileManager.default.setAttributes([.posixPermissions: NSNumber(value: permissions)], ofItemAtPath: target.path)
            return
        }
        let directory = try FileManager.default.url(for: .itemReplacementDirectory, in: .userDomainMask, appropriateFor: target, create: true)
        defer { try? FileManager.default.removeItem(at: directory) }
        let temporary = directory.appendingPathComponent(target.lastPathComponent)
        try data.write(to: temporary)
        _ = try FileManager.default.replaceItemAt(target, withItemAt: temporary)
    }
}
