import Foundation
import ZIPFoundation
import UIKit

struct TendiesResult {
    let files: [String]
    let preview: UIImage?
}

struct TendiesManager {
    static func unpack(_ url: URL) throws -> TendiesResult {
        let fm = FileManager.default
        let dest = fm.temporaryDirectory.appendingPathComponent("tendies_\(UUID().uuidString)")
        try fm.createDirectory(at: dest, withIntermediateDirectories: true)
        try fm.unzipItem(at: url, to: dest)

        var files: [String] = []
        var preview: UIImage?

        let exts = ["png", "jpg", "jpeg", "heic"]
        if let enumerator = fm.enumerator(at: dest, includingPropertiesForKeys: nil) {
            for case let file as URL in enumerator {
                files.append(file.lastPathComponent)
                if preview == nil, exts.contains(file.pathExtension.lowercased()) {
                    preview = UIImage(contentsOfFile: file.path)
                }
            }
        }
        return TendiesResult(files: files, preview: preview)
    }
}