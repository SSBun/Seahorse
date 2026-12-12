import type { CodexAuthLike } from "./codexAuth.js";
import { extractCodexAccountID } from "./codexAuth.js";

export interface ProviderModelDescriptor {
  id: string;
  name: string;
}

export type ProviderModelsRequest =
  | { provider: "openai-codex"; clientVersion: string }
  | {
      provider: "openai-compatible" | "claude-compatible";
      apiBaseURL: string;
      apiToken: string;
    };

/** Reads the provider's catalog without using a bundled model list. */
export async function fetchProviderModels(
  request: ProviderModelsRequest,
  codexAuth: CodexAuthLike,
  fetcher: typeof fetch = fetch,
): Promise<ProviderModelDescriptor[]> {
  let endpoint: URL;
  let headers: Record<string, string>;
  if (request.provider === "openai-codex") {
    const accessToken = await codexAuth.getAccessToken();
    endpoint = new URL("https://chatgpt.com/backend-api/codex/models");
    endpoint.searchParams.set("client_version", request.clientVersion);
    headers = {
      Authorization: `Bearer ${accessToken}`,
      "chatgpt-account-id": extractCodexAccountID(accessToken),
      originator: "Seahorse",
    };
  } else {
    endpoint = new URL(request.apiBaseURL.trim());
    if (!["https:", "http:"].includes(endpoint.protocol) || endpoint.username || endpoint.password) {
      throw new Error("Enter a valid HTTP or HTTPS API Base URL.");
    }
    endpoint.pathname = endpoint.pathname.replace(/\/+$/, "");
    if (request.provider === "claude-compatible" && !endpoint.pathname.endsWith("/v1")) {
      endpoint.pathname += "/v1";
    }
    endpoint.pathname += "/models";
    endpoint.hash = "";
    headers = request.provider === "claude-compatible"
      ? { "x-api-key": request.apiToken, "anthropic-version": "2023-06-01" }
      : { Authorization: `Bearer ${request.apiToken}` };
    if (request.provider === "claude-compatible") endpoint.searchParams.set("limit", "100");
  }

  const models = new Map<string, ProviderModelDescriptor>();
  const cursors = new Set<string>();
  const signal = AbortSignal.timeout(20_000);
  for (let page = 0; page < 100; page++) {
    // Never forward a provider credential to a redirected endpoint.
    const response = await fetcher(endpoint, { headers, signal, redirect: "error" });
    if (!response.ok) {
      throw new Error(`Could not load provider models (HTTP ${response.status}). Enter a model ID manually.`);
    }
    const body: unknown = await response.json();
    if (!isRecord(body)) throw new Error("The provider returned an invalid model list.");
    const entries = request.provider === "openai-codex" ? body.models : body.data;
    if (!Array.isArray(entries)) throw new Error("The provider returned an invalid model list.");
    for (const entry of entries) {
      if (!isRecord(entry)) continue;
      const id = request.provider === "openai-codex" ? entry.slug : entry.id;
      if (typeof id !== "string" || !id.trim()) continue;
      const name = entry.display_name ?? entry.name;
      models.set(id, { id, name: typeof name === "string" && name.trim() ? name : id });
    }
    if (request.provider === "openai-codex" || body.has_more !== true) {
      return [...models.values()];
    }
    const cursor = body.last_id;
    if (typeof cursor !== "string" || !cursor || cursors.has(cursor)) {
      throw new Error("The provider returned an invalid model-list cursor.");
    }
    cursors.add(cursor);
    endpoint.searchParams.set("after_id", cursor);
  }
  throw new Error("The provider model list exceeded the page limit. Enter a model ID manually.");
}

export function isProviderModelsRequest(value: unknown): value is ProviderModelsRequest {
  if (!isRecord(value)) return false;
  if (value.provider === "openai-codex") {
    return typeof value.clientVersion === "string" && /^\d+\.\d+\.\d+$/.test(value.clientVersion);
  }
  return (value.provider === "openai-compatible" || value.provider === "claude-compatible")
    && typeof value.apiBaseURL === "string" && value.apiBaseURL.trim().length > 0
    && typeof value.apiToken === "string" && value.apiToken.trim().length > 0;
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return !!value && typeof value === "object" && !Array.isArray(value);
}
