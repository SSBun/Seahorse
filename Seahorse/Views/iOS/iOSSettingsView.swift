//
//  iOSSettingsView.swift
//  Seahorse
//

#if os(iOS)
import SwiftUI
import UniformTypeIdentifiers
import ZipArchive

struct iOSSettingsView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @EnvironmentObject var appearanceManager: AppearanceManager
    @StateObject private var aiSettings = AISettings.shared
    @ObservedObject private var languageManager = LanguageManager.shared
    @State private var isImporting = false
    @State private var importError: LocalizedMessage?
    @State private var importSuccess: LocalizedStringKey?
    @State private var isImportingInProgress = false

    var body: some View {
        NavigationStack {
            List {
                Section("Appearance") {
                    Picker("App Language", selection: $languageManager.appLanguage) {
                        ForEach(AppLanguage.allCases) { language in
                            Text(verbatim: language.rawValue).tag(language)
                        }
                    }
                    Picker("Theme", selection: $appearanceManager.selectedMode) {
                        ForEach(AppearanceMode.allCases, id: \.self) { mode in
                            Text(LocalizedStringKey(mode.rawValue)).tag(mode)
                        }
                    }
                }

                Section("Data") {
                    Button(action: { isImporting = true }) {
                        HStack {
                            Label("Import Data", systemImage: "square.and.arrow.down")
                            if isImportingInProgress {
                                Spacer()
                                ProgressView()
                            }
                        }
                    }
                    .disabled(isImportingInProgress)
                }

                Section("AI") {
                    Toggle("Auto AI Parsing", isOn: $aiSettings.autoParsingEnabled)
                    if aiSettings.autoParsingEnabled {
                        Toggle("Create New Tags", isOn: $aiSettings.autoParsingCreateTags)
                    }
                    TextField(
                        "Additional Parsing Instructions",
                        text: $aiSettings.additionalParsingInstructions,
                        axis: .vertical
                    )
                    .lineLimit(3...6)
                }

                Section("About") {
                    LabeledContent("Version", value: Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "-")
                    LabeledContent("Items", value: "\(dataStorage.activeItems.count)")
                    LabeledContent("Categories", value: "\(dataStorage.categories.count)")
                    LabeledContent("Tags", value: "\(dataStorage.tags.count)")
                }
            }
            .navigationTitle("Settings")
            .fileImporter(
                isPresented: $isImporting,
                allowedContentTypes: [.zip, .folder],
                allowsMultipleSelection: false
            ) { result in
                handleImportResult(result)
            }
            .alert("Import Error", isPresented: .constant(importError != nil)) {
                Button("OK") { importError = nil }
            } message: {
                LocalizedMessageText(importError ?? "")
            }
            .alert("Import Successful", isPresented: .constant(importSuccess != nil)) {
                Button("OK") { importSuccess = nil }
            } message: {
                Text(importSuccess ?? "")
            }
        }
    }

    private func handleImportResult(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            let accessing = url.startAccessingSecurityScopedResource()

            if url.pathExtension.lowercased() == "zip" {
                importFromZip(url, accessed: accessing)
            } else {
                importFromFolder(url, accessed: accessing)
            }
        case .failure(let error):
            importError = LocalizedMessage(error)
        }
    }

    private func importFromZip(_ zipURL: URL, accessed: Bool) {
        isImportingInProgress = true

        Task {
            defer {
                if accessed { zipURL.stopAccessingSecurityScopedResource() }
            }

            do {
                let tempDir = FileManager.default.temporaryDirectory
                    .appendingPathComponent(UUID().uuidString, isDirectory: true)
                try FileManager.default.createDirectory(at: tempDir, withIntermediateDirectories: true)
                defer { try? FileManager.default.removeItem(at: tempDir) }

                guard SSZipArchive.unzipFile(atPath: zipURL.path, toDestination: tempDir.path) else {
                    throw NSError(domain: "ZIP", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to extract ZIP file"])
                }

                let exportDir = findExportRoot(in: tempDir)
                try await performImport(from: exportDir)
            } catch {
                await MainActor.run {
                    isImportingInProgress = false
                    importError = LocalizedMessage(error, prefix: "Import failed: %@")
                }
            }
        }
    }

    private func importFromFolder(_ folderURL: URL, accessed: Bool) {
        isImportingInProgress = true

        Task {
            defer {
                if accessed { folderURL.stopAccessingSecurityScopedResource() }
            }
            do {
                try await performImport(from: folderURL)
            } catch {
                await MainActor.run {
                    isImportingInProgress = false
                    importError = LocalizedMessage(error, prefix: "Import failed: %@")
                }
            }
        }
    }

    private func findExportRoot(in dir: URL) -> URL {
        let fm = FileManager.default
        if fm.fileExists(atPath: dir.appendingPathComponent("Data").path) {
            return dir
        }
        if let contents = try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil) {
            for child in contents where child.hasDirectoryPath {
                if fm.fileExists(atPath: child.appendingPathComponent("Data").path) {
                    return child
                }
            }
        }
        return dir
    }

    private func performImport(from folderURL: URL) async throws {
        let fileManager = FileManager.default
        let dataDir = folderURL.appendingPathComponent("Data", isDirectory: true)
        let imagesDir = folderURL.appendingPathComponent("Images", isDirectory: true)

        guard fileManager.fileExists(atPath: dataDir.path) else {
            await MainActor.run {
                isImportingInProgress = false
                importError = "Invalid export format: Data directory not found"
            }
            return
        }

        let decoder = JSONDecoder()

        let itemsURL = dataDir.appendingPathComponent("items.json")
        guard fileManager.fileExists(atPath: itemsURL.path) else {
            await MainActor.run {
                isImportingInProgress = false
                importError = "Invalid export format: items.json not found"
            }
            return
        }
        let items = try decoder.decode([AnyCollectionItem].self, from: Data(contentsOf: itemsURL))

        var categories: [Category] = []
        let categoriesURL = dataDir.appendingPathComponent("categories.json")
        if fileManager.fileExists(atPath: categoriesURL.path) {
            categories = try decoder.decode([Category].self, from: Data(contentsOf: categoriesURL))
        }

        var tags: [Tag] = []
        let tagsURL = dataDir.appendingPathComponent("tags.json")
        if fileManager.fileExists(atPath: tagsURL.path) {
            tags = try decoder.decode([Tag].self, from: Data(contentsOf: tagsURL))
        }

        var smartCollections: [SmartCollection] = []
        let smartCollectionsURL = dataDir.appendingPathComponent("smart-collections.json")
        if fileManager.fileExists(atPath: smartCollectionsURL.path) {
            smartCollections = try decoder.decode(
                [SmartCollection].self,
                from: Data(contentsOf: smartCollectionsURL)
            )
        }

        var imagesCopied = 0
        if fileManager.fileExists(atPath: imagesDir.path) {
            let destImagesDir = StorageManager.shared.getImagesDirectory()
            try fileManager.createDirectory(at: destImagesDir, withIntermediateDirectories: true)
            let imageFiles = try fileManager.contentsOfDirectory(at: imagesDir, includingPropertiesForKeys: nil)
            for imageFile in imageFiles {
                var isDir: ObjCBool = false
                guard fileManager.fileExists(atPath: imageFile.path, isDirectory: &isDir), !isDir.boolValue else { continue }
                let dest = destImagesDir.appendingPathComponent(imageFile.lastPathComponent)
                guard !fileManager.fileExists(atPath: dest.path) else { continue }
                try fileManager.copyItem(at: imageFile, to: dest)
                imagesCopied += 1
            }
        }

        await MainActor.run {
            for category in categories {
                if !dataStorage.categories.contains(where: { $0.name.lowercased() == category.name.lowercased() }) {
                    try? dataStorage.addCategory(category)
                }
            }
            for tag in tags {
                if !dataStorage.tags.contains(where: { $0.name.lowercased() == tag.name.lowercased() }) {
                    try? dataStorage.addTag(tag)
                }
            }
            for smartCollection in smartCollections {
                if !dataStorage.smartCollections.contains(where: {
                    $0.id == smartCollection.id
                        || $0.name.localizedCaseInsensitiveCompare(smartCollection.name) == .orderedSame
                }) {
                    try? dataStorage.addSmartCollection(smartCollection)
                }
            }
            for item in items {
                if !dataStorage.items.contains(where: { $0.id == item.id }) {
                    dataStorage.addItem(item)
                }
            }

            isImportingInProgress = false
            if imagesCopied > 0 {
                importSuccess = "Imported \(items.count) items, \(categories.count) categories, \(tags.count) tags, \(smartCollections.count) smart collections, \(imagesCopied) images"
            } else {
                importSuccess = "Imported \(items.count) items, \(categories.count) categories, \(tags.count) tags, \(smartCollections.count) smart collections"
            }
        }
    }
}

#endif
