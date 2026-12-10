import Foundation
@testable import Seahorse

@MainActor final class MetadataHarness {
    let dataStorage: DataStorage
    let id: UUID
    var bookmark: Bookmark? { dataStorage.bookmarks.first { $0.id == id } }
    var bookmarkTitle: String { didSet { if oldValue != bookmarkTitle { scheduleTitle(bookmarkTitle) } } }
    var notes: String { didSet { if oldValue != notes { scheduleNotes(notes) } } }
    var bookmarkURL: String
    var verifiedMetadata: (sourceURL: URL, value: WebMetadata)?
    var parsingMessage: LocalizedMessage?
    var parsingFailed = false
    var titleSaveTask: Task<Void,Never>?
    var notesSaveTask: Task<Void,Never>?
    var urlSaveTask: Task<Void,Never>?
    init(_ storage: DataStorage,_ value: Bookmark) {
        dataStorage=storage; id=value.id;bookmarkTitle=value.title;notes=value.notes ?? "";bookmarkURL=value.url
        verifiedMetadata=(URL(string:value.url)!,WebMetadata(title:"Website title",description:"Website summary",url:value.url))
    }
    func loadItemData() { bookmarkTitle=bookmark!.title;notes=bookmark!.notes ?? "";bookmarkURL=bookmark!.url }
    func scheduleTitle(_ value: String) {
        titleSaveTask?.cancel()
        titleSaveTask=Task { @MainActor in
            try? await Task.sleep(for:.milliseconds(300));guard !Task.isCancelled,var record=bookmark else{return}
            record.title=value;try? dataStorage.updateBookmark(record)
        }
    }
    func scheduleNotes(_ value: String) {
        notesSaveTask?.cancel()
        notesSaveTask=Task { @MainActor in
            try? await Task.sleep(for:.milliseconds(300));guard !Task.isCancelled,var record=bookmark else{return}
            record.notes=value;try? dataStorage.updateBookmark(record)
        }
    }
    func applyVerifiedMetadata() {
        guard let loaded = verifiedMetadata, var updated = bookmark else { return }
        guard let storedURL = URL(string: updated.url),
              let editedURL = URL(string: bookmarkURL),
              WebPageAccess.sameSource(loaded.sourceURL, storedURL),
              WebPageAccess.sameSource(loaded.sourceURL, editedURL) else {
            verifiedMetadata = nil
            parsingMessage = LocalizedMessage(WebPageAccessError.sourceChanged)
            parsingFailed = true
            return
        }
        updated.title = bookmarkTitle
        updated.notes = notes
        updated.url = bookmarkURL
        updated.metadata = loaded.value
        updated.icon = loaded.value.faviconURL ?? updated.icon
        if BookmarkParsingPolicy.isPlaceholderTitle(updated.title), let title = loaded.value.title {
            updated.title = title
        }
        if updated.notes?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true {
            updated.notes = loaded.value.description
        }
        updated.modifiedDate = Date()
        do {
            try dataStorage.updateBookmark(updated)
            titleSaveTask?.cancel()
            urlSaveTask?.cancel()
            notesSaveTask?.cancel()
            verifiedMetadata = nil
            loadItemData()
            parsingMessage = "Webpage metadata updated."
            parsingFailed = false
        } catch {
            parsingMessage = LocalizedMessage(error)
            parsingFailed = true
        }
    }

}
@main struct MetadataApplyProbe {
    @MainActor static func main() async throws {
        StoragePathManager.shared.customPath=FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString).path
        let db=MockDatabase();let category=Category(name:"None",icon:"folder",color:.blue);try db.saveCategory(category)
        let original=Bookmark(title:"Existing title",url:"https://fixture.invalid/article",categoryId:category.id,notes:"")
        try db.saveBookmark(original)
        let storage=DataStorage(database:db)
        for _ in 0..<100 {if storage.bookmarks.contains(where:{$0.id==original.id}){break};try await Task.sleep(for:.milliseconds(10))}
        let view=MetadataHarness(storage,original)
        let start=ContinuousClock.now
        view.bookmarkTitle="Fresh handwritten title";view.notes="Fresh handwritten notes"
        view.applyVerifiedMetadata()
        let immediateDuration=start.duration(to:.now)
        let immediate=storage.bookmarks.first{$0.id==original.id}!
        try await Task.sleep(for:.milliseconds(450))
        let settled=storage.bookmarks.first{$0.id==original.id}!
        let preserved=immediate.title=="Fresh handwritten title" && immediate.notes=="Fresh handwritten notes" && settled.title==immediate.title && settled.notes==immediate.notes && view.bookmarkTitle==settled.title && view.notes==settled.notes
        let rows:[String:Any]=["preserved":preserved,"immediateTitle":immediate.title,"immediateNotes":immediate.notes ?? "","settledTitle":settled.title,"settledNotes":settled.notes ?? "","metadataTitle":settled.metadata?.title ?? "","categoryPreserved":settled.categoryId==original.categoryId,"tagsPreserved":settled.tagIds==original.tagIds,"immediateApplyWithinDebounce":immediateDuration < .milliseconds(300),"immediateDuration":String(describing:immediateDuration),"totalDuration":String(describing:start.duration(to:.now))]
        try JSONSerialization.data(withJSONObject:rows,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[1]))
        precondition(preserved == true)
    }
}
