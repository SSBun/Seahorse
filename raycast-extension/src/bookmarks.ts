import { execFile } from "node:child_process";
import { readFile } from "node:fs/promises";
import { homedir } from "node:os";
import { join } from "node:path";
import { promisify } from "node:util";

const execFileAsync = promisify(execFile);

interface Bookmark {
  id: string;
  title: string;
  url: string;
  notes?: string;
  poster?: string;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

export async function readBookmarks(): Promise<Bookmark[]> {
  const { stdout } = await execFileAsync("/usr/bin/osascript", [
    "-l", "JavaScript", "-e",
    `ObjC.import("Foundation");
const preferences = $.NSUserDefaults.alloc.initWithSuiteName("com.csl.cool.Seahorse");
const path = preferences.stringForKey("seahorse.storage.customPath");
path.isNil() ? "" : ObjC.unwrap(path);`,
  ], { timeout: 10_000 });
  const library = stdout.trim() || join(homedir(), "Library", "Application Support", "Seahorse");
  const contents = await readFile(join(library, "Data", "items.json"), "utf8");
  const items: unknown = JSON.parse(contents);
  if (!Array.isArray(items)) {
    throw new Error("Invalid Seahorse library");
  }

  const bookmarks: Bookmark[] = [];
  for (const item of items) {
    if (!isRecord(item) || item.itemType !== "bookmark" || !isRecord(item.bookmark)) continue;

    const { id, title, url, notes, deletedAt, metadata } = item.bookmark;
    if (deletedAt != null || typeof id !== "string" || typeof title !== "string" || typeof url !== "string") {
      continue;
    }

    const posterURL = isRecord(metadata) ? metadata.imageURL : undefined;
    const poster = typeof posterURL === "string" && canOpenBookmark(posterURL) ? posterURL : undefined;
    bookmarks.push({ id, title, url, notes: typeof notes === "string" ? notes : undefined, poster });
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
