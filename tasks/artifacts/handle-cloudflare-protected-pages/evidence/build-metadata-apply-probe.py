from pathlib import Path
import hashlib,json
out=Path(__file__).parent
root=out.parents[3]
source=(root/'Seahorse/Views/Previews/ItemDetailView.swift').read_text()
body=source[source.index('    private func applyVerifiedMetadata()'):source.index('    private func startAIParsing()',source.index('    private func applyVerifiedMetadata()'))].replace('private func applyVerifiedMetadata','func applyVerifiedMetadata')
before=body.replace('        updated.title = bookmarkTitle\n        updated.notes = notes\n        updated.url = bookmarkURL\n','').replace('            titleSaveTask?.cancel()\n            urlSaveTask?.cancel()\n            notesSaveTask?.cancel()\n','')
prefix='''import Foundation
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
'''
suffix='''}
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
        precondition(preserved == EXPECTED)
    }
}
'''
for name,method,expected in [('MetadataApplyBeforeProbe',before,'false'),('MetadataApplyProbe',body,'true')]:
    (out/(name+'.swift')).write_text(prefix+method+suffix.replace('EXPECTED',expected))
(out/'metadata-apply-source.json').write_text(json.dumps({'path':'Seahorse/Views/Previews/ItemDetailView.swift','sourceSHA256':hashlib.sha256(source.encode()).hexdigest(),'extractedMethodSHA256':hashlib.sha256(body.encode()).hexdigest(),'boundary':'抽取生产方法，使用实际DataStorage/MockDatabase；didSet模拟SwiftUI onChange的300ms保存，非完整GUI。'},ensure_ascii=False,indent=2)+'\n')
