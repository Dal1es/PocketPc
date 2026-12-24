import SwiftUI
import UniformTypeIdentifiers

struct DesktopView: View {
    @StateObject private var store = PocketPCStore()
    @State private var showingImporter = false
    @State private var selectedTab = "Desktop"
    @State private var status = "Ready"

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "pc")
                        .font(.title2)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("PocketPC").font(.headline)
                        Text("Experimental Windows environment")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Circle().fill(.green).frame(width: 8, height: 8)
                    Text("Local").font(.caption).foregroundStyle(.secondary)
                }
                .padding()

                HStack(spacing: 10) {
                    desktopTile("This PC", system: "desktopcomputer", detail: "C: Drive") {
                        selectedTab = "C: Drive"
                    }
                    desktopTile("Import files", system: "square.and.arrow.down", detail: "EXE · MSI · ZIP") {
                        showingImporter = true
                    }
                }
                .padding(.horizontal)

                List {
                    Section(selectedTab == "C: Drive" ? "C: Drive" : "Imported files") {
                        if selectedTab == "C: Drive" {
                            Label("Program Files", systemImage: "folder")
                            Label("Users", systemImage: "folder")
                            Label("Windows", systemImage: "folder")
                        } else if store.files.isEmpty {
                            ContentUnavailableView(
                                "No files imported",
                                systemImage: "doc",
                                description: Text("Use Import files to add setup.exe, .msi or archive files.")
                            )
                        } else {
                            ForEach(store.files, id: \.self) { file in
                                Label(file.lastPathComponent, systemImage: icon(for: file))
                                    .lineLimit(1)
                            }
                        }
                    }

                    Section("Runtime status") {
                        Label("Windows execution engine not connected", systemImage: "exclamationmark.triangle")
                            .foregroundStyle(.orange)
                        Text("This prototype stores and organizes installers. It cannot run EXE files until a compatible runtime is integrated.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }
                .listStyle(.insetGrouped)

                HStack {
                    Image(systemName: "square.grid.2x2.fill")
                    Text("PocketPC")
                    Spacer()
                    Text(status).foregroundStyle(.secondary)
                }
                .font(.caption)
                .padding()
                .background(.ultraThinMaterial)
            }
            .background(Color(red: 0.07, green: 0.08, blue: 0.11))
            .navigationBarHidden(true)
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [.item],
                allowsMultipleSelection: true
            ) { result in
                do {
                    let urls = try result.get()
                    try store.importFiles(urls)
                    status = "Imported \(urls.count) file(s)"
                } catch {
                    status = "Import failed"
                }
            }
        }
    }

    private func desktopTile(_ title: String, system: String, detail: String,
                             action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: system).font(.system(size: 26))
                Text(title).font(.headline)
                Text(detail).font(.caption2).foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, minHeight: 92, alignment: .leading)
            .padding()
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
        }
        .buttonStyle(.plain)
    }

    private func icon(for url: URL) -> String {
        switch url.pathExtension.lowercased() {
        case "exe": return "app"
        case "msi": return "shippingbox"
        case "zip", "7z": return "archivebox"
        default: return "doc"
        }
    }
}
