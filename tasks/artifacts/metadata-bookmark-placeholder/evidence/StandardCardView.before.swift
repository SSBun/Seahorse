#if os(macOS)
//
//  StandardCardView.swift
//  Seahorse
//
//  Created by caishilin on 2025/11/14.
//  Renamed from BookmarkCardView on 2025/12/01.
//  Redesigned on 2025/12/02 to support all item types.
//

import SwiftUI
import AppKit
import UniformTypeIdentifiers
import Kingfisher

struct StandardCardView: View {
    @Environment(\.locale) private var locale
    @EnvironmentObject var dataStorage: DataStorage
    @Environment(ItemDetailState.self) private var itemDetailState
    @EnvironmentObject var autoParsingService: AutoParsingService
    @StateObject private var appearanceManager = AppearanceManager.shared
    let item: AnyCollectionItem
    let allowsImageLoading: Bool
    @State private var isHovered = false
    @State private var showingEditSheet = false
    @State private var loadedImagePath: String?

    init(item: AnyCollectionItem, allowsImageLoading: Bool = true) {
        self.item = item
        self.allowsImageLoading = allowsImageLoading
    }

    // Extract specific item types - O(1) lookup via DataStorage cache
    private var bookmark: Bookmark? { dataStorage.item(for: item.id)?.asBookmark }
    private var imageItem: ImageItem? { dataStorage.item(for: item.id)?.asImageItem }
    private var textItem: TextItem? { dataStorage.item(for: item.id)?.asTextItem }
    
    // MARK: - Computed Properties
    
    private var displayTitle: String {
        if let bookmark = bookmark {
            return bookmark.title
        } else if let imageItem = imageItem {
            if let url = URL(string: imageItem.imagePath) {
                return url.lastPathComponent
            }
            return imageItem.imagePath
        } else if let textItem = textItem {
            let firstLine = textItem.firstLine
            if !firstLine.isEmpty {
                return String(firstLine)
            }
            return textItem.contentPreview
        }
        return "Untitled"
    }
    
    private var displayDomain: String? {
        if let bookmark = bookmark, let url = URL(string: bookmark.url) {
            return url.host ?? bookmark.url
        }
        return nil
    }
    
    private var categoryId: UUID {
        bookmark?.categoryId ?? imageItem?.categoryId ?? textItem?.categoryId ?? UUID()
    }
    
    private var tagIds: [UUID] {
        bookmark?.tagIds ?? imageItem?.tagIds ?? textItem?.tagIds ?? []
    }
    
    private var isParsed: Bool {
        bookmark?.isParsed ?? imageItem?.isParsed ?? textItem?.isParsed ?? false
    }
    
    private var addedDate: Date {
        bookmark?.addedDate ?? imageItem?.addedDate ?? textItem?.addedDate ?? Date()
    }
    
    private var timeAgo: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .abbreviated
        return formatter.localizedString(for: addedDate, relativeTo: Date())
    }
    
    private var isFavorite: Bool {
        bookmark?.isFavorite ?? imageItem?.isFavorite ?? textItem?.isFavorite ?? false
    }
    
    // MARK: - Cached Lookups (Performance Optimization)

    /// O(1) category lookup using DataStorage cache
    private var category: Category? {
        dataStorage.category(for: categoryId)
    }

    /// O(1) tags lookup using DataStorage cache
    private var tags: [Tag] {
        dataStorage.tags(for: tagIds)
    }
    
    // MARK: - Preview Area
    
    @ViewBuilder
    private var previewArea: some View {
        Group {
            switch item.itemType {
            case .bookmark:
                // Gradient + Icon for bookmarks (or OGP Image)
                VStack(spacing: 0) {
                    if let bookmark = bookmark,
                       let metadata = bookmark.metadata,
                       let previewURL = metadata.imageURL,
                       allowsImageLoading || loadedImagePath == previewURL {
                        GeometryReader { geo in
                            previewImage(
                                for: previewURL,
                                size: geo.size,
                                cacheKey: bookmarkPreviewCacheKey(for: bookmark)
                            )
                        }
                        .onAppear {
                            // Configure timeout
                            KingfisherManager.shared.downloader.downloadTimeout = 10.0
                        }
                    } else {
                        // No OGP image - show link icon with blur
                        ZStack {
                            Rectangle()
                                .fill(Color.gray.opacity(0.1))
                                .overlay(
                                    Rectangle()
                                        .fill(Color.gray.opacity(0.05))
                                )
                            
                            if bookmark != nil {
                                Image(systemName: "link.circle.fill")
                                    .font(.system(size: 60))
                                    .foregroundStyle(.secondary.opacity(0.5))
                            }
                        }
                    }
                    
                    // Bottom margin for non-image cards
                    Spacer()
                        .frame(height: bottomBarHeight + titleHeight)
                }
                
            case .image:
                // Actual image preview - fills entire card
                if let imageItem = imageItem,
                   !imageItem.imagePath.isEmpty,
                   allowsImageLoading || loadedImagePath == imageItem.imagePath {
                    let resolvedPath = StorageManager.shared.resolveImagePath(imageItem.imagePath)
                    if let url = URL(string: imageItem.imagePath), (url.scheme == "http" || url.scheme == "https") {
                        // Remote Image - use Kingfisher with disk cache
                        GeometryReader { geo in
                            KFImage.url(url)
                                .placeholder {
                                    Color.gray.opacity(0.1)
                                }
                                .onSuccess { result in
                                    completePerformanceImageLoad(
                                        path: imageItem.imagePath,
                                        role: "grid_image_remote",
                                        succeeded: true,
                                        cacheType: String(describing: result.cacheType)
                                    )
                                }
                                .onFailure { _ in
                                    completePerformanceImageLoad(
                                        path: imageItem.imagePath,
                                        role: "grid_image_remote",
                                        succeeded: false,
                                        cacheType: "none"
                                    )
                                }
                                .setProcessor(DownsamplingImageProcessor(size: geo.size))
                                .scaleFactor(NSScreen.main?.backingScaleFactor ?? 2.0)
                                .loadDiskFileSynchronously()
                                .cacheOriginalImage()
                                .fade(duration: 0.25)
                                .cancelOnDisappear(true)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .contentShape(Rectangle())
                        }
                        .onAppear {
                            KingfisherManager.shared.downloader.downloadTimeout = 10.0
                        }
                    } else {
                        // Local Image - use Kingfisher with DownsamplingImageProcessor
                        GeometryReader { geo in
                            let fileURL = URL(fileURLWithPath: resolvedPath)
                            KFImage.url(fileURL)
                                .placeholder {
                                    Color.gray.opacity(0.1)
                                }
                                .onSuccess { result in
                                    completePerformanceImageLoad(
                                        path: imageItem.imagePath,
                                        role: "grid_image_local",
                                        succeeded: true,
                                        cacheType: String(describing: result.cacheType)
                                    )
                                }
                                .onFailure { _ in
                                    completePerformanceImageLoad(
                                        path: imageItem.imagePath,
                                        role: "grid_image_local",
                                        succeeded: false,
                                        cacheType: "none"
                                    )
                                }
                                .setProcessor(DownsamplingImageProcessor(size: geo.size))
                                .scaleFactor(NSScreen.main?.backingScaleFactor ?? 2.0)
                                .loadDiskFileSynchronously()
                                .cacheOriginalImage()
                                .fade(duration: 0.25)
                                .cancelOnDisappear(true)
                                .resizable()
                                .aspectRatio(contentMode: .fill)
                                .frame(width: geo.size.width, height: geo.size.height)
                                .clipped()
                                .contentShape(Rectangle())
                        }
                    }
                } else {
                    // Fallback gradient (empty path)
                    ZStack {
                        Rectangle()
                            .fill(LinearGradient(
                                colors: [Color.green.opacity(0.6), Color.teal.opacity(0.6)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ))
                        Image(systemName: "photo.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(.white.opacity(0.8))
                            .shadow(color: .black.opacity(0.2), radius: 4)
                    }
                }
                
            case .text:
                // Text content preview - fills entire card
                VStack(spacing: 0) {
                    ZStack(alignment: .topLeading) {
                        Rectangle()
                            .fill(Color(nsColor: .textBackgroundColor))
                        
                        if let textItem = textItem {
                            Text(textItem.content)
                                .font(.system(size: 12))
                                .foregroundStyle(.primary)
                                .lineLimit(8)
                                .padding(12)
                        }
                    }
                    
                    // Bottom margin for non-image cards
                    Spacer()
                        .frame(height: bottomBarHeight + titleHeight)
                }
            }
        }
    }
    
    // MARK: - Bottom Container
    
    @ViewBuilder
    private var bottomContainer: some View {
        VStack(spacing: 0) {
            // Title Section (Optional)
            if isTitleVisible {
                Text(displayTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .frame(height: 20, alignment: .top) // Fixed height for text area
                    .padding(.horizontal, 10)
                    .padding(.top, 4)
                    .padding(.bottom, 2)
            }
            
            // Metadata Bar
            HStack(spacing: 5) {
                // Favorite Toggle
                Button(action: toggleFavorite) {
                    Image(systemName: isFavorite ? "star.fill" : "star")
                        .font(.system(size: 10))
                        .foregroundStyle(isFavorite ? .yellow : .secondary)
                }
                .buttonStyle(.plain)
                
                // Use cached category lookup
                if let category = category {
                    let categoryColor = Color(hex: category.colorHex) ?? .blue
                    Text("#\(category.name.lowercased())")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(categoryColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(categoryColor.opacity(0.1))
                        .cornerRadius(3)
                        .layoutPriority(1000) // Highest priority for category
                }
                
                // Tags - use cached tags lookup
                ForEach(Array(tags.enumerated()), id: \.element.id) { index, tag in
                    let tagColor = Color(hex: tag.colorHex) ?? .blue
                    // Higher priority for earlier tags (decreasing priority)
                    let priority = Double(tags.count - index)
                    Text("#\(tag.name.lowercased())")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(tagColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 1.5)
                        .background(tagColor.opacity(0.1))
                        .cornerRadius(3)
                        .layoutPriority(priority)
                }
                
                Spacer()
                
                // Type badge
                HStack(spacing: 3) {
                    Image(systemName: itemTypeIcon)
                        .font(.system(size: 8))
                    Text(LocalizedStringKey(itemTypeLabel))
                        .font(.system(size: 8))
                }
                .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .frame(height: bottomBarHeight)
        }
        .background {
            // Optimized: Use semi-transparent background instead of expensive .thickMaterial
            Rectangle()
                .fill(Color.black.opacity(0.5))
        }
    }
    
    // MARK: - Body
    
    private let bottomBarHeight: CGFloat = 28
    private let titleHeight: CGFloat = 26 // 20 + 4 top + 2 bottom
    
    private var isTitleVisible: Bool {
        item.itemType != .image
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Layer 1: Preview area fills entire card
            previewArea
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .contentShape(RoundedRectangle(cornerRadius: 12))
            
            // Layer 2: Bottom Container (Title + Metadata) overlays on top
            bottomContainer
                .zIndex(1)

            // Layer 3: Parsing fire effect overlay
            if autoParsingService.parsingItemId == item.id {
                ParsingFireEffect()
                    .zIndex(2)
            }

            if autoParsingService.status(for: item.id) == .failed {
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            autoParsingService.retryBookmark(id: item.id)
                        } label: {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                                .padding(8)
                                .background(.regularMaterial, in: Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Retry bookmark enrichment")
                        .help(Text(verbatim: autoParsingService.failureMessage(for: item.id, locale: locale)
                            ?? Localization.string("Enrichment failed. Click to retry.", locale: locale)))
                    }
                    Spacer()
                }
                .padding(8)
                .zIndex(3)
            }
        }
        .background {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(NSColor.controlBackgroundColor))
        }
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .contentShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 4)
        .aspectRatio(appearanceManager.cardAspectRatio.value ?? (4/3), contentMode: .fit)
        .scaleEffect(isHovered ? 1.02 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: isHovered)
        .onHover { hovering in
            isHovered = hovering
        }
        .onAppear {
            ListPerformanceMonitor.shared.recordCellAppeared(
                itemType: item.itemType.rawValue
            )
            if shouldBeginPerformanceImageLoad, let path = performanceImagePath {
                beginPerformanceImageLoad(path: path)
            }
        }
        .onDisappear {
            ListPerformanceMonitor.shared.recordCellDisappeared()
            if let path = performanceImagePath {
                cancelPerformanceImageLoad(path: path)
            }
        }
        .onChange(of: allowsImageLoading) { _, allowsImageLoading in
            guard let path = performanceImagePath else { return }
            if allowsImageLoading {
                if loadedImagePath != path {
                    beginPerformanceImageLoad(path: path)
                }
            } else {
                cancelPerformanceImageLoad(path: path)
            }
        }
        .onChange(of: performanceImagePath) { oldPath, newPath in
            if let oldPath {
                cancelPerformanceImageLoad(path: oldPath)
            }
            if allowsImageLoading,
               let newPath,
               loadedImagePath != newPath {
                beginPerformanceImageLoad(path: newPath)
            }
        }
        .onDrag {
            Log.info("item_drag source_started view=grid item_type=\(item.itemType.rawValue)", category: .ui)
            return NSItemProvider.seahorseItem(id: item.id, suggestedName: displayTitle)
        } preview: {
            dragPreview
        }
        .contextMenu {
            contextMenuContent
        }
        .onTapGesture {
            guard NSApp.currentEvent?.type != .leftMouseUp || NSApp.currentEvent?.clickCount == 1 else { return }
            openDetailWindow(onDoubleClick: handleDoubleTap)
        }
        .simultaneousGesture(TapGesture(count: 2).onEnded {
            handleDoubleTap()
        })
        .sheet(isPresented: $showingEditSheet) {
            Group {
                if let imageItem = imageItem {
                    AddImageView(editingItem: imageItem)
                } else if let textItem = textItem {
                    AddTextView(editingItem: textItem)
                }
            }
            .liveAppLanguage()
        }
    }
    
    // MARK: - Helper Properties
    
    private var itemTypeIcon: String {
        switch item.itemType {
        case .bookmark: return "link"
        case .image: return "photo"
        case .text: return "doc.text"
        }
    }
    
    private var itemTypeLabel: String {
        switch item.itemType {
        case .bookmark: return "Link"
        case .image: return "Image"
        case .text: return "Note"
        }
    }

    private func performanceImageRole(for path: String) -> String? {
        switch item.itemType {
        case .bookmark:
            return isRemoteImagePath(path)
                ? "grid_bookmark_preview_remote"
                : "grid_bookmark_preview_local"
        case .image:
            return isRemoteImagePath(path) ? "grid_image_remote" : "grid_image_local"
        case .text:
            return nil
        }
    }

    private var performanceImagePath: String? {
        switch item.itemType {
        case .bookmark:
            return bookmark?.metadata?.imageURL
        case .image:
            guard let path = imageItem?.imagePath, !path.isEmpty else { return nil }
            return path
        case .text:
            return nil
        }
    }

    private var shouldBeginPerformanceImageLoad: Bool {
        allowsImageLoading && loadedImagePath != performanceImagePath
    }

    private func beginPerformanceImageLoad(path: String) {
        guard let role = performanceImageRole(for: path) else { return }
        ListPerformanceMonitor.shared.beginImageLoad(
            itemID: item.id,
            role: role,
            resource: path
        )
    }

    private func cancelPerformanceImageLoad(path: String) {
        guard let role = performanceImageRole(for: path) else { return }
        ListPerformanceMonitor.shared.cancelImageLoad(
            itemID: item.id,
            role: role,
            resource: path
        )
    }
    
    // MARK: - Drag Preview
    
    private var dragPreview: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.accentColor.opacity(0.15))
                    .frame(width: 36, height: 36)
                
                Image(systemName: itemTypeIcon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(Color.accentColor)
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(displayTitle)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.primary)
                    .lineLimit(1)
                
                Text(LocalizedStringKey(itemTypeLabel))
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(width: 220, height: 56)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(NSColor.windowBackgroundColor))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.accentColor.opacity(0.2), lineWidth: 1)
        )
        .shadow(color: .black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
    
    private func bookmarkPreviewCacheKey(for bookmark: Bookmark) -> String {
        "bookmark-preview-\(bookmark.id.uuidString)"
    }

    @ViewBuilder
    private func previewImage(for path: String, size: CGSize, cacheKey: String? = nil) -> some View {
        if let remoteURL = URL(string: path),
           let scheme = remoteURL.scheme,
           scheme == "http" || scheme == "https" {
            let resource = ImageResource(downloadURL: remoteURL, cacheKey: cacheKey)
            // Remote URL - use Kingfisher with disk cache
            KFImage(source: .network(resource))
                .placeholder {
                    Rectangle()
                        .fill(Color.gray.opacity(0.1))
                }
                .onSuccess { result in
                    completePerformanceImageLoad(
                        path: path,
                        role: "grid_bookmark_preview_remote",
                        succeeded: true,
                        cacheType: String(describing: result.cacheType)
                    )
                }
                .onFailure { _ in
                    completePerformanceImageLoad(
                        path: path,
                        role: "grid_bookmark_preview_remote",
                        succeeded: false,
                        cacheType: "none"
                    )
                }
                .setProcessor(DownsamplingImageProcessor(size: CGSize(width: max(size.width, 400), height: max(size.height, 300))))
                .scaleFactor(NSScreen.main?.backingScaleFactor ?? 2.0)
                .loadDiskFileSynchronously(false)
                .backgroundDecode()
                .cacheOriginalImage()
                .fade(duration: 0.25)
                .cancelOnDisappear(true)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size.width, height: size.height)
                .clipped()
                .contentShape(Rectangle())
        } else {
            // Local file - use Kingfisher with DownsamplingImageProcessor
            let resolvedPath = StorageManager.shared.resolveImagePath(path)
            let fileURL = URL(fileURLWithPath: resolvedPath)
            KFImage.url(fileURL)
                .placeholder {
                    Rectangle()
                        .fill(Color.gray.opacity(0.1))
                }
                .onSuccess { result in
                    completePerformanceImageLoad(
                        path: path,
                        role: "grid_bookmark_preview_local",
                        succeeded: true,
                        cacheType: String(describing: result.cacheType)
                    )
                }
                .onFailure { _ in
                    completePerformanceImageLoad(
                        path: path,
                        role: "grid_bookmark_preview_local",
                        succeeded: false,
                        cacheType: "none"
                    )
                }
                .setProcessor(DownsamplingImageProcessor(size: CGSize(width: max(size.width, 400), height: max(size.height, 300))))
                .scaleFactor(NSScreen.main?.backingScaleFactor ?? 2.0)
                .loadDiskFileSynchronously(false)
                .backgroundDecode()
                .cacheOriginalImage()
                .fade(duration: 0.25)
                .cancelOnDisappear(true)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: size.width, height: size.height)
                .clipped()
                .contentShape(Rectangle())
        }
    }

    private func isRemoteImagePath(_ path: String) -> Bool {
        guard let scheme = URL(string: path)?.scheme else { return false }
        return scheme == "http" || scheme == "https"
    }

    private func completePerformanceImageLoad(
        path: String,
        role: String,
        succeeded: Bool,
        cacheType: String
    ) {
        if succeeded, performanceImagePath == path {
            loadedImagePath = path
        }
        ListPerformanceMonitor.shared.completeImageLoad(
            itemID: item.id,
            role: role,
            resource: path,
            succeeded: succeeded,
            cacheType: cacheType
        )
    }
    
    // MARK: - Context Menu
    
    @ViewBuilder
    private var contextMenuContent: some View {
        // Common Actions
        Button(action: toggleFavorite) {
            Label(LocalizedStringKey(isFavorite ? "Unfavorite" : "Favorite"), systemImage: isFavorite ? "star.slash" : "star")
        }
        
        Divider()
        
        switch item.itemType {
        case .bookmark:
            if let bookmark = bookmark {
                if autoParsingService.status(for: bookmark.id) == .failed {
                    Button(action: {
                        autoParsingService.retryBookmark(id: bookmark.id)
                    }) {
                        Label("Retry Enrichment", systemImage: "arrow.clockwise")
                    }
                }

                Button(action: {
                    openDetailWindow(startsAIParsing: true)
                }) {
                    Label("AI Parse…", systemImage: "sparkles")
                }

                Button(action: {
                    openDetailWindow()
                }) {
                    Label("Edit", systemImage: "pencil")
                }
                
                Button(action: {
                    if let url = URL(string: bookmark.url) {
                        NSWorkspace.shared.open(url)
                    }
                }) {
                    Label("Open in Browser", systemImage: "safari")
                }
                
                Button(action: {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(bookmark.url, forType: .string)
                }) {
                    Label("Copy URL", systemImage: "doc.on.doc")
                }
                
                Divider()
                
                Button(role: .destructive, action: {
                    do { try dataStorage.deleteItem(item) } catch { Log.error("Failed to delete item: \\(error)", category: .ui) }
                }) {
                    Label("Move to Trash", systemImage: "trash")
                }
            }
            
        case .image:
            if let imageItem = imageItem {
                Button(action: {
                    if !imageItem.imagePath.isEmpty {
                        if let remoteURL = URL(string: imageItem.imagePath),
                           let scheme = remoteURL.scheme,
                           (scheme == "http" || scheme == "https") {
                            NSWorkspace.shared.open(remoteURL)
                        } else {
                            let absolutePath = StorageManager.shared.resolveImagePath(imageItem.imagePath)
                            let imageURL = URL(fileURLWithPath: absolutePath)
                            NSWorkspace.shared.open(imageURL)
                        }
                    }
                }) {
                    Label("Open Image", systemImage: "photo")
                }
                
                Button(action: {
                    if !imageItem.imagePath.isEmpty {
                        if let remoteURL = URL(string: imageItem.imagePath),
                           let scheme = remoteURL.scheme,
                           (scheme == "http" || scheme == "https") {
                            NSWorkspace.shared.open(remoteURL)
                        } else {
                            let absolutePath = StorageManager.shared.resolveImagePath(imageItem.imagePath)
                            let imageURL = URL(fileURLWithPath: absolutePath)
                            NSWorkspace.shared.activateFileViewerSelecting([imageURL])
                        }
                    }
                }) {
                    Label("Show in Finder", systemImage: "folder")
                }
                
                Divider()
                
                Button(role: .destructive, action: {
                    do { try dataStorage.deleteItem(item) } catch { Log.error("Failed to delete item: \\(error)", category: .ui) }
                }) {
                    Label("Move to Trash", systemImage: "trash")
                }
            }
            
        case .text:
            Button(action: {
                showingEditSheet = true
            }) {
                Label("AI Parse", systemImage: "pencil")
            }
            
            if let textItem = textItem {
                Button(action: {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(textItem.content, forType: .string)
                }) {
                    Label("Copy", systemImage: "doc.on.doc")
                }
            }
            
            Divider()
            
            Button(role: .destructive, action: {
                do { try dataStorage.deleteItem(item) } catch { Log.error("Failed to delete item: \\(error)", category: .ui) }
            }) {
                Label("Move to Trash", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Actions

    private func openDetailWindow(startsAIParsing: Bool = false, onDoubleClick: (() -> Void)? = nil) {
        let startedAt = ProcessInfo.processInfo.systemUptime
        Log.info("detail_open cell_tap source=grid item_type=\(item.itemType.rawValue)", category: .performance)
        itemDetailState.showItem(
            item.id,
            source: "grid",
            requestedAt: startedAt,
            startsAIParsing: startsAIParsing,
            onDoubleClick: onDoubleClick
        )
    }
    
    private func handleDoubleTap() {
        Log.info("detail_open double_click source=grid item_type=\(item.itemType.rawValue)", category: .performance)
        switch item.itemType {
        case .bookmark:
            if let bookmark = bookmark, let url = URL(string: bookmark.url) {
                NSWorkspace.shared.open(url)
            }
        case .image:
            if let imageItem = imageItem, !imageItem.imagePath.isEmpty {
                if let remoteURL = URL(string: imageItem.imagePath),
                   let scheme = remoteURL.scheme,
                   (scheme == "http" || scheme == "https") {
                    NSWorkspace.shared.open(remoteURL)
                } else {
                    let absolutePath = StorageManager.shared.resolveImagePath(imageItem.imagePath)
                    let imageURL = URL(fileURLWithPath: absolutePath)
                    NSWorkspace.shared.open(imageURL)
                }
            }
        case .text:
            showingEditSheet = true
        }
    }
    
    private func toggleFavorite() {
        var newItem = item
        
        if var bookmark = bookmark {
            bookmark.isFavorite.toggle()
            newItem = AnyCollectionItem(bookmark)
        } else if var imageItem = imageItem {
            imageItem.isFavorite.toggle()
            newItem = AnyCollectionItem(imageItem)
        } else if var textItem = textItem {
            textItem.isFavorite.toggle()
            newItem = AnyCollectionItem(textItem)
        }
        
        dataStorage.updateItem(newItem)
    }
}

// MARK: - Preview

#Preview {
    let dataStorage = DataStorage.preview
    let sampleBookmark = Bookmark(
        title: "Apple",
        url: "https://www.apple.com",
        icon: "apple.logo",
        categoryId: dataStorage.categories.first?.id ?? UUID()
    )
    
    StandardCardView(item: AnyCollectionItem(sampleBookmark))
        .environmentObject(dataStorage)
        .frame(width: 280)
        .padding()
}

#endif
