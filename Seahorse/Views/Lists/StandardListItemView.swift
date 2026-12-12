#if os(macOS)
//
//  StandardListItemView.swift
//  Seahorse
//
//  Created by caishilin on 2025/12/02.
//

import SwiftUI
import UniformTypeIdentifiers
import Kingfisher

struct StandardListItemView: View {
    @EnvironmentObject var dataStorage: DataStorage
    @Environment(ItemDetailState.self) private var itemDetailState
    let item: AnyCollectionItem
    let allowsImageLoading: Bool
    @State private var isHovered = false
    @State private var loadedImagePath: String?
    private let rowHeight: CGFloat = 64

    init(item: AnyCollectionItem, allowsImageLoading: Bool = true) {
        self.item = item
        self.allowsImageLoading = allowsImageLoading
    }

    // Extract specific item types
    private var bookmark: Bookmark? { item.asBookmark }
    private var imageItem: ImageItem? { item.asImageItem }
    private var textItem: TextItem? { item.asTextItem }
    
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
    
    private var displaySubtitle: String? {
        if let bookmark = bookmark {
            return bookmark.url
        } else if let textItem = textItem {
            return textItem.contentPreview
        }
        return nil
    }
    
    private var addedDate: Date {
        bookmark?.addedDate ?? imageItem?.addedDate ?? textItem?.addedDate ?? Date()
    }
    
    private var isFavorite: Bool {
        bookmark?.isFavorite ?? imageItem?.isFavorite ?? textItem?.isFavorite ?? false
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon / Thumbnail
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(LinearGradient(
                        colors: gradientColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))

                if let bookmark = bookmark {
                    BookmarkIconView(
                        iconString: bookmark.icon,
                        size: 20,
                        allowsImageLoading: allowsImageLoading,
                        onRemoteLoadResult: completeBookmarkIconLoad
                    )
                        .frame(width: 30, height: 30)
                } else if let imageItem = imageItem,
                          !imageItem.imagePath.isEmpty,
                          allowsImageLoading || loadedImagePath == imageItem.imagePath {
                    let resolvedPath = StorageManager.shared.resolveImagePath(imageItem.imagePath)
                    if let url = URL(string: imageItem.imagePath), (url.scheme == "http" || url.scheme == "https") {
                        // Optimized: Use downsampling for remote images
                        KFImage(url)
                            .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 40, height: 40)))
                            .cacheMemoryOnly()
                            .onSuccess { result in
                                if performanceImagePath == imageItem.imagePath {
                                    loadedImagePath = imageItem.imagePath
                                }
                                ListPerformanceMonitor.shared.completeImageLoad(
                                    itemID: item.id,
                                    role: "list_image_remote",
                                    resource: imageItem.imagePath,
                                    succeeded: true,
                                    cacheType: String(describing: result.cacheType)
                                )
                            }
                            .onFailure { _ in
                                ListPerformanceMonitor.shared.completeImageLoad(
                                    itemID: item.id,
                                    role: "list_image_remote",
                                    resource: imageItem.imagePath,
                                    succeeded: false,
                                    cacheType: "none"
                                )
                            }
                            .cancelOnDisappear(true)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 40, height: 40)
                    } else {
                        let fileURL = URL(fileURLWithPath: resolvedPath)
                        KFImage.url(fileURL)
                            .setProcessor(DownsamplingImageProcessor(size: CGSize(width: 80, height: 80)))
                            .scaleFactor(NSScreen.main?.backingScaleFactor ?? 2.0)
                            .cacheMemoryOnly()
                            .onSuccess { result in
                                if performanceImagePath == imageItem.imagePath {
                                    loadedImagePath = imageItem.imagePath
                                }
                                ListPerformanceMonitor.shared.completeImageLoad(
                                    itemID: item.id,
                                    role: "list_image_local",
                                    resource: imageItem.imagePath,
                                    succeeded: true,
                                    cacheType: String(describing: result.cacheType)
                                )
                            }
                            .onFailure { _ in
                                ListPerformanceMonitor.shared.completeImageLoad(
                                    itemID: item.id,
                                    role: "list_image_local",
                                    resource: imageItem.imagePath,
                                    succeeded: false,
                                    cacheType: "none"
                                )
                            }
                            .placeholder {
                                Image(systemName: "photo")
                                    .font(.system(size: 16))
                                    .foregroundStyle(.white.opacity(0.6))
                            }
                            .cancelOnDisappear(true)
                            .resizable()
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 40, height: 40)
                    }
                } else {
                    Image(systemName: itemTypeIcon)
                        .font(.system(size: 20))
                        .foregroundStyle(.white)
                }
            }
            .frame(width: 40, height: 40)
            .clipShape(RoundedRectangle(cornerRadius: 6))
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text(displayTitle)
                        .font(.system(size: 13))
                        .fontWeight(.medium)
                        .lineLimit(1)
                        .truncationMode(.tail)
                    
                    Spacer(minLength: 0)
                }
                
                if let subtitle = displaySubtitle {
                    Text(subtitle)
                        .font(.system(size: 11))
                        .foregroundStyle(.secondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .clipped()
            
            // Type Badge
            Text(LocalizedStringKey(itemTypeLabel))
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .padding(.horizontal, 6)
                .padding(.vertical, 2)
                .background(Color.secondary.opacity(0.1))
                .cornerRadius(4)
            
            // Favorite button
            Button(action: toggleFavorite) {
                Image(systemName: isFavorite ? "star.fill" : "star")
                    .font(.system(size: 12))
                    .foregroundStyle(isFavorite ? .yellow : .secondary)
            }
            .buttonStyle(.plain)
            .opacity(isHovered || isFavorite ? 1.0 : 0.5)
            
            // Date
            Text(addedDate, style: .date)
                .font(.system(size: 11))
                .foregroundStyle(.secondary)
                .frame(width: 80, alignment: .trailing)
        }
        .padding(.horizontal, 12)
        .frame(height: rowHeight)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(isHovered ? Color(NSColor.controlBackgroundColor) : Color.clear)
        )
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
            Log.info("item_drag source_started view=list item_type=\(item.itemType.rawValue)", category: .ui)
            return NSItemProvider.seahorseItem(id: item.id, suggestedName: displayTitle)
        }
        .gesture(
            TapGesture(count: 2)
                .exclusively(before: TapGesture(count: 1))
                .onEnded { gesture in
                    switch gesture {
                    case .first:
                        handleDoubleTap()
                    case .second:
                        openDetailWindow()
                    }
                }
        )
        .contextMenu {
            if bookmark != nil {
                Button {
                    openDetailWindow(startsAIParsing: true)
                } label: {
                    Label("AI Parse…", systemImage: "sparkles")
                }

                Button {
                    openDetailWindow()
                } label: {
                    Label("Edit", systemImage: "pencil")
                }

                Divider()
            }

            Button(role: .destructive, action: {
                do { try dataStorage.deleteItem(item) } catch { Log.error("Failed to delete item: (error)", category: .ui) }
            }) {
                Label("Move to Trash", systemImage: "trash")
            }
        }
    }
    
    // MARK: - Helpers
    
    private var gradientColors: [Color] {
        switch item.itemType {
        case .bookmark: return [Color.blue.opacity(0.6), Color.purple.opacity(0.6)]
        case .image: return [Color.green.opacity(0.6), Color.teal.opacity(0.6)]
        case .text: return [Color.orange.opacity(0.6), Color.pink.opacity(0.6)]
        }
    }
    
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
        if bookmark != nil {
            return "list_bookmark_icon_remote"
        }
        guard imageItem != nil else { return nil }
        if let url = URL(string: path),
           url.scheme == "http" || url.scheme == "https" {
            return "list_image_remote"
        }
        return "list_image_local"
    }

    private var performanceImagePath: String? {
        if let bookmark,
           bookmark.icon.hasPrefix("http://") || bookmark.icon.hasPrefix("https://") {
            return bookmark.icon
        }
        guard let path = imageItem?.imagePath, !path.isEmpty else { return nil }
        return path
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

    private func completeBookmarkIconLoad(
        iconString: String,
        succeeded: Bool,
        cacheType: String
    ) {
        if succeeded, bookmark?.icon == iconString {
            loadedImagePath = iconString
        }
        ListPerformanceMonitor.shared.completeImageLoad(
            itemID: item.id,
            role: "list_bookmark_icon_remote",
            resource: iconString,
            succeeded: succeeded,
            cacheType: cacheType
        )
    }
    
    // MARK: - Actions

    private func openDetailWindow(startsAIParsing: Bool = false, onDoubleClick: (() -> Void)? = nil) {
        let startedAt = ProcessInfo.processInfo.systemUptime
        Log.info("detail_open cell_tap source=list item_type=\(item.itemType.rawValue)", category: .performance)
        itemDetailState.showItem(
            item.id,
            source: "list",
            requestedAt: startedAt,
            startsAIParsing: startsAIParsing,
            onDoubleClick: onDoubleClick
        )
    }
    
    private func toggleFavorite() {
        // TODO: Implement generic favorite toggle
        // For now only bookmarks support favorite in UI properly
        if var bookmark = bookmark {
            bookmark.isFavorite.toggle()
            try? dataStorage.updateBookmark(bookmark)
        }
    }
    
    private func handleDoubleTap() {
        Log.info("detail_open double_click source=list item_type=\(item.itemType.rawValue)", category: .performance)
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
            // TODO: Edit text
            break
        }
    }
}

#endif
