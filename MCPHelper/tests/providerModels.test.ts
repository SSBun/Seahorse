import { describe, expect, it, vi } from "vitest";
import type { CodexAuthLike } from "../src/codexAuth.js";
import { fetchProviderModels } from "../src/providerModels.js";

const auth = {
  getAccessToken: async () => `header.${Buffer.from(JSON.stringify({
    "https://api.openai.com/auth": { chatgpt_account_id: "account-1" },
  })).toString("base64url")}.signature`,
} as CodexAuthLike;

describe("provider model discovery", () => {
  it("reads new Codex slugs from the account catalog without a built-in list", async () => {
    const fetcher = vi.fn(async (input: string | URL | Request, init?: RequestInit) => {
      expect(String(input)).toBe("https://chatgpt.com/backend-api/codex/models?client_version=1.16.0");
      expect(new Headers(init?.headers).get("chatgpt-account-id")).toBe("account-1");
      expect(init?.redirect).toBe("error");
      return Response.json({ models: [{ slug: "provider-new-model", display_name: "New Model" }] });
    });
    await expect(fetchProviderModels({ provider: "openai-codex", clientVersion: "1.16.0" }, auth, fetcher))
      .resolves.toEqual([{ id: "provider-new-model", name: "New Model" }]);
  });

  it("uses the configured OpenAI base path and preserves model IDs", async () => {
    const fetcher = vi.fn(async (input: string | URL | Request, init?: RequestInit) => {
      expect(String(input)).toBe("https://provider.example/proxy/v1/models");
      expect(new Headers(init?.headers).get("authorization")).toBe("Bearer provider-token");
      return Response.json({ data: [{ id: "vendor/model:latest" }] });
    });
    await expect(fetchProviderModels({
      provider: "openai-compatible", apiBaseURL: "https://provider.example/proxy/v1/", apiToken: "provider-token",
    }, auth, fetcher)).resolves.toEqual([{ id: "vendor/model:latest", name: "vendor/model:latest" }]);
  });

  it("follows Anthropic model pagination without duplicating v1", async () => {
    const fetcher = vi.fn(async (input: string | URL | Request, init?: RequestInit) => {
      const url = new URL(String(input));
      expect(url.pathname).toBe("/proxy/v1/models");
      expect(new Headers(init?.headers).get("x-api-key")).toBe("provider-token");
      return url.searchParams.has("after_id")
        ? Response.json({ data: [{ id: "second", display_name: "Second" }], has_more: false })
        : Response.json({ data: [{ id: "first" }], has_more: true, last_id: "first" });
    });
    await expect(fetchProviderModels({
      provider: "claude-compatible", apiBaseURL: "https://provider.example/proxy/v1", apiToken: "provider-token",
    }, auth, fetcher)).resolves.toEqual([{ id: "first", name: "first" }, { id: "second", name: "Second" }]);
    expect(fetcher).toHaveBeenCalledTimes(2);
  });

  it("reports an unavailable catalog instead of substituting bundled models", async () => {
    await expect(fetchProviderModels({
      provider: "openai-compatible", apiBaseURL: "https://provider.example/v1", apiToken: "provider-token",
    }, auth, async () => new Response("private upstream error", { status: 404 })))
      .rejects.toThrow("HTTP 404");
  });

  it("does not loop on a repeated pagination cursor", async () => {
    await expect(fetchProviderModels({
      provider: "claude-compatible", apiBaseURL: "https://provider.example", apiToken: "provider-token",
    }, auth, async () => Response.json({ data: [], has_more: true, last_id: "same" })))
      .rejects.toThrow("invalid model-list cursor");
  });
});
