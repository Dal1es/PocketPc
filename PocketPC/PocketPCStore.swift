import Foundation
import SwiftUI

@MainActor
final class PocketPCStore: ObservableObject {
    @Published private(set) var files: [URL] = []

    private let fm = FileManager.default

    private var root: URL {
        fm.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }

    private var inbox: URL { root.appendingPathComponent("C/Users/PocketPC/Downloads", isDirectory: true) }

    init() {
        do {
            try createVirtualDrive()
            reload()
        } catch {
            print("PocketPC storage initialization failed: \(error)")
        }
    }

    func createVirtualDrive() throws {
        let directories = [
            "C/Windows",
            "C/Program Files",
            "C/Program Files (x86)",
            "C/Users/PocketPC/Desktop",
            "C/Users/PocketPC/Documents",
            "C/Users/PocketPC/Downloads",
            "C/Temp"
        ]
        for path in directories {
            try fm.createDirectory(
                at: root.appendingPathComponent(path, isDirectory: true),
                withIntermediateDirectories: true
            )
        }
    }

    func importFiles(_ urls: [URL]) throws {
        for source in urls {
            let accessed = source.startAccessingSecurityScopedResource()
            defer {
                if accessed { source.stopAccessingSecurityScopedResource() }
            }

            let destination = uniqueDestination(for: source.lastPathComponent)
            try fm.copyItem(at: source, to: destination)
        }
        reload()
    }

    func reload() {
        let contents = (try? fm.contentsOfDirectory(
            at: inbox,
            includingPropertiesForKeys: [.isRegularFileKey],
            options: [.skipsHiddenFiles]
        )) ?? []
        files = contents.sorted { $0.lastPathComponent.localizedCaseInsensitiveCompare($1.lastPathComponent) == .orderedAscending }
    }

    private func uniqueDestination(for name: String) -> URL {
        let base = (name as NSString).deletingPathExtension
        let ext = (name as NSString).pathExtension
        var candidate = inbox.appendingPathComponent(name)
        var index = 2

        while fm.fileExists(atPath: candidate.path) {
            let newName = ext.isEmpty ? "\(base) (\(index))" : "\(base) (\(index)).\(ext)"
            candidate = inbox.appendingPathComponent(newName)
            index += 1
        }
        return candidate
    }
}
