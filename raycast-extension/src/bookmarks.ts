import { readFile } from "node:fs/promises";
import { homedir } from "node:os";
import { join } from "node:path";

interface Bookmark {
  id: string;
  title: string;
  url: string;
  notes?: string;
  favicon?: string;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

export async function readBookmarks(libraryFolder?: string): Promise<Bookmark[]> {
  const library = libraryFolder || join(homedir(), "Library", "Application Support", "Seahorse");
  const contents = await readFile(join(library, "Data", "items.json"), "utf8");
  const items: unknown = JSON.parse(contents);
  if (!Array.isArray(items)) {
    throw new Error("Invalid Seahorse library");
  }

  const bookmarks: Bookmark[] = [];
  for (const item of items) {
    if (!isRecord(item) || item.itemType !== "bookmark" || !isRecord(item.bookmark)) continue;

    const { id, title, url, notes, deletedAt, icon, metadata } = item.bookmark;
    if (deletedAt != null || typeof id !== "string" || typeof title !== "string" || typeof url !== "string") {
      continue;
    }

    const metadataIcon = isRecord(metadata) ? metadata.faviconURL : undefined;
    const favicon = [icon, metadataIcon].find(
      (value): value is string => typeof value === "string" && canOpenBookmark(value),
    );
    const defaultFavicon = canOpenBookmark(url) ? new URL("/favicon.ico", url).href : undefined;
    bookmarks.push({ id, title, url, notes: typeof notes === "string" ? notes : undefined, favicon: favicon ?? defaultFavicon });
  }
  return bookmarks;
}

export function canOpenBookmark(url: string): boolean {
  const protocol = URL.parse(url)?.protocol;
  return protocol === "https:" || protocol === "http:";
}

export function searchBookmarks(bookmarks: Bookmark[], query: string): Bookmark[] {
  const terms = query.toLowerCase().split(/\s+/).filter(Boolean);
  if (terms.length === 0) return bookmarks;

  return bookmarks.filter(({ title, url, notes }) => {
    const text = `${title}\n${url}\n${notes ?? ""}`.toLowerCase();
    return terms.every((term) => text.includes(term));
  });
}
