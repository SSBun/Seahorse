import { z } from "zod";
import type { McpServer } from "@modelcontextprotocol/sdk/server/mcp.js";
import type { ToolAnnotations } from "@modelcontextprotocol/sdk/types.js";
import type { BridgeClient, BridgePayload } from "./bridgeClient.js";

export const searchBookmarksShape = {
  query: z.string().default(""),
  limit: z.number().int().min(1).max(100).optional(),
  offset: z.number().int().min(0).optional(),
  categoryId: z.string().uuid().optional(),
  tagIds: z.array(z.string().uuid()).optional(),
  favoriteOnly: z.boolean().optional(),
};

const getBookmarkShape = {
  id: z.string().uuid(),
};

export const getBookmarksShape = {
  ids: z.array(z.string().uuid()).min(1).max(100),
};

export const deleteItemShape = {
  id: z.string().uuid(),
};

const createBookmarkShape = {
  url: z.string().min(1),
  title: z.string().optional(),
  notes: z.string().nullable().optional(),
  categoryId: z.string().uuid().optional(),
  tagIds: z.array(z.string().uuid()).optional(),
  isFavorite: z.boolean().optional(),
};

export const updateBookmarkShape = {
  id: z.string().uuid(),
  title: z.string().optional(),
  url: z.string().optional(),
  notes: z.string().nullable().optional(),
  categoryId: z.string().uuid().optional(),
  tagIds: z.array(z.string().uuid()).optional(),
  isFavorite: z.boolean().optional(),
  posterImageURL: z.string().url().optional(),
  posterImagePath: z.string().min(1).optional(),
};

const searchNameShape = {
  query: z.string().default(""),
};

const mergeTagsShape = {
  sourceId: z.string().uuid(),
  targetId: z.string().uuid(),
};

interface SeahorseTool {
  name: string;
  title: string;
  description: string;
  schema: z.AnyZodObject;
  writes: boolean;
  destructive: boolean;
  returnsBookmarks: boolean;
}

export const seahorseTools = [
  tool("search_bookmarks", "Search bookmarks",
    "Search bookmarks by text, category, tags, or favorite status. Use offset to page through results.",
    searchBookmarksShape, { returnsBookmarks: true }),
  tool("get_bookmark", "Get bookmark", "Read full details for one bookmark by ID.",
    getBookmarkShape, { returnsBookmarks: true }),
  tool("get_bookmarks", "Get bookmarks", "Read full details for multiple bookmarks by ID.",
    getBookmarksShape, { returnsBookmarks: true }),
  tool("create_bookmark", "Create bookmark", "Save a URL as a bookmark, with optional title, notes, category, tags, and favorite status.",
    createBookmarkShape, { writes: true, returnsBookmarks: true }),
  tool("update_bookmark", "Update bookmark",
    "Edit a bookmark by ID. Supplied tag IDs replace its current tags. Null notes clear the notes. Omitted fields stay unchanged.",
    updateBookmarkShape, { writes: true, returnsBookmarks: true }),
  tool("delete_item", "Delete item",
    "Move an item to Trash or permanently delete it if already in Trash.",
    deleteItemShape, { writes: true, destructive: true }),
  tool("list_tags", "List tags", "List collection tags and their IDs.", {}),
  tool("search_tags", "Search tags", "Search collection tags by name.", searchNameShape),
  tool("delete_tag", "Delete tag", "Delete a tag and remove it from every item that uses it.",
    deleteItemShape, { writes: true, destructive: true }),
  tool("merge_tags", "Merge tags",
    "Move all items and smart collection rules from sourceId to targetId, then remove the source tag. The target tag is kept.",
    mergeTagsShape, { writes: true, destructive: true }),
  tool("list_categories", "List categories", "List collection categories and their IDs.", {}),
  tool("search_categories", "Search categories", "Search collection categories by name.", searchNameShape),
];

export function registerTools(server: McpServer, bridge: BridgeClient): void {
  for (const { name, title, description, schema, writes, destructive } of seahorseTools) {
    const annotations: ToolAnnotations = { readOnlyHint: !writes, destructiveHint: destructive };
    server.registerTool(name, { title, description, inputSchema: schema, annotations }, async (args) => {
      const result = await bridge.call(name, args as BridgePayload);
      return { content: [{ type: "text", text: JSON.stringify(result, null, 2) }] };
    });
  }
}

function tool(
  name: string,
  title: string,
  description: string,
  shape: z.ZodRawShape,
  options: Partial<Pick<SeahorseTool, "writes" | "destructive" | "returnsBookmarks">> = {},
): SeahorseTool {
  return {
    name,
    title,
    description,
    schema: z.object(shape),
    writes: options.writes ?? false,
    destructive: options.destructive ?? false,
    returnsBookmarks: options.returnsBookmarks ?? false,
  };
}
