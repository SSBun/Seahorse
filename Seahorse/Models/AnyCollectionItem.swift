//
//  AnyCollectionItem.swift
//  Seahorse
//
//  Created by caishilin on 2025/12/01.
//

import Foundation

/// Type-erased wrapper for CollectionItem to enable heterogeneous arrays
struct AnyCollectionItem: Identifiable, Codable, Sendable {
    let id: UUID
    let itemType: CollectionItemType
    
    private enum CodingKeys: String, CodingKey {
        case id, itemType, bookmark, imageItem, textItem
    }
    
    // Stored item
    private var bookmark: Bookmark?
    private var imageItem: ImageItem?
    private var textItem: TextItem?
    
    // MARK: - Initializers
    
    init(_ bookmark: Bookmark) {
        self.id = bookmark.id
        self.itemType = .bookmark
        self.bookmark = bookmark
    }
    
    init(_ imageItem: ImageItem) {
        self.id = imageItem.id
        self.itemType = .image
        self.imageItem = imageItem
    }
    
    init(_ textItem: TextItem) {
        self.id = textItem.id
        self.itemType = .text
        self.textItem = textItem
    }
    
    // MARK: - Codable
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        itemType = try container.decode(CollectionItemType.self, forKey: .itemType)
        
        switch itemType {
        case .bookmark:
            bookmark = try? container.decode(Bookmark.self, forKey: .bookmark)
        case .image:
            imageItem = try? container.decode(ImageItem.self, forKey: .imageItem)
        case .text:
            textItem = try? container.decode(TextItem.self, forKey: .textItem)
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(itemType, forKey: .itemType)
        
        switch itemType {
        case .bookmark:
            if let bookmark = bookmark {
                try container.encode(bookmark, forKey: .bookmark)
            }
        case .image:
            if let imageItem = imageItem {
                try container.encode(imageItem, forKey: .imageItem)
            }
        case .text:
            if let textItem = textItem {
                try container.encode(textItem, forKey: .textItem)
            }
        }
    }
    
    // MARK: - Accessors
    
    var asBookmark: Bookmark? { bookmark }
    var asImageItem: ImageItem? {imageItem }
    var asTextItem: TextItem? { textItem }
    
    /// Get the added date from any item type
    var addedDate: Date {
        if let bookmark = bookmark {
            return bookmark.addedDate
        } else if let imageItem = imageItem {
            return imageItem.addedDate
        } else if let textItem = textItem {
            return textItem.addedDate
        }
        return Date()
    }

    /// Get the category ID from any item type
    var categoryId: UUID {
        if let bookmark = bookmark {
            return bookmark.categoryId
        } else if let imageItem = imageItem {
            return imageItem.categoryId
        } else if let textItem = textItem {
            return textItem.categoryId
        }
        fatalError("AnyCollectionItem has no underlying item")
    }

    /// Get the tag IDs from any item type
    var tagIds: [UUID] {
        if let bookmark = bookmark {
            return bookmark.tagIds
        } else if let imageItem = imageItem {
            return imageItem.tagIds
        } else if let textItem = textItem {
            return textItem.tagIds
        }
        return []
    }

    var deletedAt: Date? {
        get {
            bookmark?.deletedAt ?? imageItem?.deletedAt ?? textItem?.deletedAt
        }
        set {
            switch itemType {
            case .bookmark:
                bookmark?.deletedAt = newValue
            case .image:
                imageItem?.deletedAt = newValue
            case .text:
                textItem?.deletedAt = newValue
            }
        }
    }

    var isDeleted: Bool { deletedAt != nil }
}

// NOTE:
// Do NOT add `Equatable`/`Hashable` conformance that only compares `id`.
// SwiftUI may treat items as "unchanged" and skip view updates when the payload (title/metadata/etc.) changes.
