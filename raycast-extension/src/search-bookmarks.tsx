import { Action, ActionPanel, Grid, Icon } from "@raycast/api";
import { useEffect, useMemo, useState } from "react";
import { canOpenBookmark, readBookmarks, searchBookmarks } from "./bookmarks";

export default function SearchBookmarks() {
  const [bookmarks, setBookmarks] = useState<Awaited<ReturnType<typeof readBookmarks>>>([]);
  const [query, setQuery] = useState("");
  const [error, setError] = useState<string>();
  const [loading, setLoading] = useState(true);
  const [revision, setRevision] = useState(0);

  useEffect(() => {
    let active = true;
    setLoading(true);
    setError(undefined);
    readBookmarks().then(
      (items) => {
        if (!active) return;
        setBookmarks(items);
        setLoading(false);
      },
      (reason: unknown) => {
        if (!active) return;
        setBookmarks([]);
        setError(loadErrorMessage(reason));
        setLoading(false);
      },
    );
    return () => {
      active = false;
    };
  }, [revision]);

  const results = useMemo(() => searchBookmarks(bookmarks, query), [bookmarks, query]);
  const refresh = () => setRevision((current) => current + 1);

  return (
    <Grid
      columns={3}
      aspectRatio="3/2"
      inset={Grid.Inset.Zero}
      filtering={false}
      isLoading={loading}
      onSearchTextChange={setQuery}
      searchBarPlaceholder="Search Seahorse bookmarks…"
    >
      {!loading && results.length === 0 && (
        <Grid.EmptyView
          icon={error ? Icon.Warning : Icon.Bookmark}
          title={error ? "Could Not Read Seahorse Bookmarks" : "No Bookmarks Found"}
          description={error ?? (query.trim() ? "Try a different search term." : "Save a bookmark in Seahorse and refresh.")}
          actions={
            <ActionPanel>
              <Action title="Refresh Bookmarks" icon={Icon.ArrowClockwise} onAction={refresh} />
            </ActionPanel>
          }
        />
      )}
      {results.map((bookmark) => (
        <Grid.Item
          key={bookmark.id}
          id={bookmark.id}
          content={bookmark.poster ? { source: bookmark.poster, fallback: Icon.Bookmark } : Icon.Bookmark}
          title={bookmark.title.trim() || bookmark.url}
          subtitle={bookmark.url}
          actions={
            <ActionPanel>
              {canOpenBookmark(bookmark.url) && <Action.OpenInBrowser url={bookmark.url} />}
              <Action.CopyToClipboard title="Copy Bookmark URL" content={bookmark.url} />
              <Action title="Refresh Bookmarks" icon={Icon.ArrowClockwise} onAction={refresh} />
            </ActionPanel>
          }
        />
      ))}
    </Grid>
  );
}

function loadErrorMessage(reason: unknown): string {
  const code = (reason as NodeJS.ErrnoException | undefined)?.code;
  if (code === "ENOENT") return "Seahorse’s current library has no Data/items.json. Save a bookmark in Seahorse and refresh.";
  if (code === "EACCES" || code === "EPERM") return "Raycast cannot access Seahorse’s current library. Check macOS file access permissions.";
  return "Could not read Seahorse’s library settings or Data/items.json. Check Seahorse’s storage location and refresh.";
}
