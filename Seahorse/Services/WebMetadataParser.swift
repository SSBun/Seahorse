import Darwin
import Foundation

/// Extracts bookmark metadata from the document head in a single UTF-8 scan.
enum WebMetadataParser {
    private static let metaKeys: Set<String> = [
        "og:title", "og:description", "og:site_name", "og:image",
        "twitter:title", "twitter:description", "twitter:image", "description"
    ]

    static func parse(_ html: String, baseURL: URL) -> WebMetadata {
        var html = html
        return html.withUTF8 { bytes in
            var scanner = Scanner(bytes: bytes)
            var properties: [String: String] = [:]
            var names: [String: String] = [:]
            var icons: [String: String] = [:]
            var pageTitle: String?
            var templateDepth = 0
            var hasHead = false

            while let tag = scanner.nextTag() {
                if scanner.matches(tag.name, "template") {
                    templateDepth = tag.isClosing ? max(0, templateDepth - 1) : templateDepth + 1
                    scanner.skipTag()
                    continue
                }
                if !tag.isClosing {
                    if scanner.matches(tag.name, "script") {
                        scanner.skipRawText(until: "script")
                        continue
                    }
                    if scanner.matches(tag.name, "style") {
                        scanner.skipRawText(until: "style")
                        continue
                    }
                    if scanner.matches(tag.name, "title") {
                        let text = scanner.readRawText(until: "title")
                        if templateDepth == 0, pageTitle == nil, let text {
                            pageTitle = scanner.string(text)
                        }
                        continue
                    }
                }
                if templateDepth == 0 {
                    if scanner.matches(tag.name, "head") {
                        if tag.isClosing { break }
                        hasHead = true
                    }
                    if hasHead, scanner.matches(tag.name, "body") { break }
                    if !tag.isClosing, scanner.matches(tag.name, "meta") {
                        let attributes = scanner.attributes("property", "name", value: "content")
                        guard let content = attributes.value, !content.isEmpty else { continue }
                        if let range = attributes.primary {
                            let key = scanner.string(range)
                            if metaKeys.contains(key), properties[key] == nil {
                                properties[key] = scanner.string(content)
                            }
                        }
                        if let range = attributes.secondary {
                            let key = scanner.string(range)
                            if metaKeys.contains(key), names[key] == nil {
                                names[key] = scanner.string(content)
                            }
                        }
                        continue
                    }
                    if !tag.isClosing, scanner.matches(tag.name, "link") {
                        let attributes = scanner.attributes("rel", nil, value: "href")
                        if let rel = attributes.primary, let value = attributes.value, !value.isEmpty {
                            if let key = scanner.iconRelation(rel), icons[key] == nil {
                                let href = scanner.string(value)
                                if href != "data:," { icons[key] = href }
                            }
                        }
                        continue
                    }
                }
                scanner.skipTag()
            }

            func value(_ key: String) -> String? { properties[key] ?? names[key] }
            func resolve(_ path: String) -> String { URL(string: path, relativeTo: baseURL)?.absoluteString ?? path }
            let icon = icons["icon"] ?? icons["shortcut icon"] ?? icons["apple-touch-icon"]
            return WebMetadata(
                title: value("og:title") ?? value("twitter:title") ?? pageTitle,
                description: value("og:description") ?? value("twitter:description") ?? value("description"),
                imageURL: (value("og:image") ?? value("twitter:image")).map(resolve),
                siteName: value("og:site_name"),
                faviconURL: icon.map(resolve) ?? baseURL.host.map { "https://\($0)/favicon.ico" }
            )
        }
    }

    private struct Scanner {
        let bytes: UnsafeBufferPointer<UInt8>
        private var cursor = 0

        init(bytes: UnsafeBufferPointer<UInt8>) { self.bytes = bytes }

        mutating func nextTag() -> (name: Range<Int>, isClosing: Bool)? {
            while let start = findByte(60, from: cursor) {
                cursor = start + 1
                if matchesAt(cursor, "!--") {
                    cursor += 3
                    while cursor < bytes.count, !matchesAt(cursor, "-->") { cursor += 1 }
                    cursor = min(bytes.count, cursor + 3)
                    continue
                }
                if cursor < bytes.count, bytes[cursor] == 33 || bytes[cursor] == 63 {
                    skipTag()
                    continue
                }
                let isClosing = cursor < bytes.count && bytes[cursor] == 47
                if isClosing { cursor += 1 }
                let name = readName()
                if !name.isEmpty { return (name, isClosing) }
            }
            cursor = bytes.count
            return nil
        }

        mutating func attributes(_ primary: StaticString, _ secondary: StaticString?, value: StaticString)
            -> (primary: Range<Int>?, secondary: Range<Int>?, value: Range<Int>?) {
            var result: (primary: Range<Int>?, secondary: Range<Int>?, value: Range<Int>?)
            while let attribute = nextAttribute() {
                if result.primary == nil, matches(attribute.name, primary) {
                    result.primary = attribute.value
                } else if result.value == nil, matches(attribute.name, value) {
                    result.value = attribute.value
                } else if let secondary, result.secondary == nil, matches(attribute.name, secondary) {
                    result.secondary = attribute.value
                }
            }
            return result
        }

        mutating func skipTag() {
            while cursor < bytes.count {
                let byte = bytes[cursor]
                cursor += 1
                if byte == 62 { return }
                if byte == 34 || byte == 39 {
                    cursor = findByte(byte, from: cursor).map { $0 + 1 } ?? bytes.count
                }
            }
        }

        mutating func skipRawText(until name: StaticString) { _ = readRawText(until: name) }

        mutating func readRawText(until name: StaticString) -> Range<Int>? {
            skipTag()
            let textStart = cursor
            while let end = findByte(60, from: cursor) {
                cursor = end + 1
                let nameEnd = end + 2 + name.utf8CodeUnitCount
                if nameEnd < bytes.count, bytes[end + 1] == 47,
                   matches(end + 2..<nameEnd, name), isNameEnd(bytes[nameEnd]) {
                    cursor = nameEnd
                    skipTag()
                    return textStart..<end
                }
            }
            cursor = bytes.count
            return nil
        }

        func matches(_ range: Range<Int>, _ token: StaticString) -> Bool {
            range.count == token.utf8CodeUnitCount && matchesAt(range.lowerBound, token)
        }

        func iconRelation(_ range: Range<Int>) -> String? {
            if matches(range, "icon") { return "icon" }
            if matches(range, "shortcut icon") { return "shortcut icon" }
            if matches(range, "apple-touch-icon") { return "apple-touch-icon" }
            return nil
        }

        func string(_ range: Range<Int>) -> String { String(decoding: bytes[range], as: UTF8.self) }

        private mutating func readName() -> Range<Int> {
            let start = cursor
            while cursor < bytes.count, !isNameEnd(bytes[cursor]) { cursor += 1 }
            return start..<cursor
        }

        private mutating func nextAttribute() -> (name: Range<Int>, value: Range<Int>)? {
            while cursor < bytes.count {
                skipSpace()
                guard cursor < bytes.count else { return nil }
                if bytes[cursor] == 62 {
                    cursor += 1
                    return nil
                }
                let name = readName()
                guard !name.isEmpty else {
                    cursor += 1
                    continue
                }
                skipSpace()
                guard cursor < bytes.count, bytes[cursor] == 61 else { return (name, cursor..<cursor) }
                cursor += 1
                skipSpace()
                guard cursor < bytes.count else { return (name, cursor..<cursor) }
                let quote = bytes[cursor]
                if quote == 34 || quote == 39 {
                    cursor += 1
                    let start = cursor
                    let end = findByte(quote, from: start) ?? bytes.count
                    cursor = end < bytes.count ? end + 1 : end
                    return (name, start..<end)
                }
                let start = cursor
                while cursor < bytes.count, !isSpace(bytes[cursor]), bytes[cursor] != 62 { cursor += 1 }
                return (name, start..<cursor)
            }
            return nil
        }

        private func matchesAt(_ index: Int, _ token: StaticString) -> Bool {
            guard index + token.utf8CodeUnitCount <= bytes.count else { return false }
            let expected = token.utf8Start
            for offset in 0..<token.utf8CodeUnitCount {
                let byte = bytes[index + offset]
                let folded = byte >= 65 && byte <= 90 ? byte + 32 : byte
                if folded != expected[offset] { return false }
            }
            return true
        }

        private func findByte(_ byte: UInt8, from index: Int) -> Int? {
            guard index < bytes.count, let base = bytes.baseAddress,
                  let match = memchr(base + index, Int32(byte), bytes.count - index) else { return nil }
            return base.distance(to: match.assumingMemoryBound(to: UInt8.self))
        }

        private mutating func skipSpace() {
            while cursor < bytes.count, isSpace(bytes[cursor]) { cursor += 1 }
        }

        private func isNameEnd(_ byte: UInt8) -> Bool {
            isSpace(byte) || byte == 61 || byte == 62 || byte == 47 || byte == 60
        }

        private func isSpace(_ byte: UInt8) -> Bool {
            byte == 32 || byte == 9 || byte == 10 || byte == 12 || byte == 13
        }
    }
}
