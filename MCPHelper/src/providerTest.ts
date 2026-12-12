import { randomUUID } from "node:crypto";
import { createPiAgent, type AgentConfiguration } from "./agentRuntime.js";
import type { CodexAuthLike } from "./codexAuth.js";

export interface ProviderTestRequest {
  configuration: AgentConfiguration;
  purpose: "agent" | "imageGeneration";
}

export interface ProviderTestResult {
  scope: "inference" | "model-access";
}

/** Tests a draft connection without collection tools, saved settings, or image generation. */
export async function testProvider(
  request: ProviderTestRequest,
  codexAuth: CodexAuthLike,
  signal: AbortSignal,
  fetcher: typeof fetch = fetch,
): Promise<ProviderTestResult> {
  const configuration = request.configuration;
  if (!configuration.model.trim()) throw new Error("Enter a model ID.");
  signal.throwIfAborted();

  if (request.purpose === "imageGeneration" && configuration.provider === "openai-compatible") {
    const endpoint = new URL(configuration.apiBaseURL);
    if (!["http:", "https:"].includes(endpoint.protocol) || endpoint.username || endpoint.password) {
      throw new Error("Enter a valid HTTP or HTTPS API Base URL.");
    }
    endpoint.pathname = `${endpoint.pathname.replace(/\/+$/, "")}/models/${encodeURIComponent(configuration.model.trim())}`;
    endpoint.hash = "";
    const response = await fetcher(endpoint, {
      headers: { Authorization: `Bearer ${configuration.apiToken}` },
      signal,
      redirect: "error",
    });
    if (!response.ok) throw new Error(`Model access check failed with HTTP ${response.status}.`);
    const model: unknown = await response.json();
    if (!model || typeof model !== "object" || !("id" in model)
        || model.id !== configuration.model.trim()) {
      throw new Error("The provider returned an invalid model response.");
    }
    return { scope: "model-access" };
  }

  if (request.purpose === "imageGeneration" && configuration.provider === "claude-compatible") {
    throw new Error("This provider does not support image generation.");
  }

  const agent = createPiAgent(configuration, [], randomUUID(), codexAuth);
  agent.state.systemPrompt = "This is a connection check. Reply only with OK. Do not use tools.";
  if (configuration.provider === "openai-codex") {
    // A one-shot check must not leave a cached WebSocket session behind.
    const stream = agent.streamFn;
    agent.streamFn = (model, context, options) => stream(model, context, { ...options, transport: "sse" });
  }
  if (configuration.provider !== "openai-codex") {
    agent.onPayload = (payload) => ({ ...payload as Record<string, unknown>, max_tokens: 16 });
  }
  const abort = () => agent.abort();
  signal.addEventListener("abort", abort, { once: true });
  try {
    signal.throwIfAborted();
    await agent.prompt("Reply with OK.");
    signal.throwIfAborted();
    const message = agent.state.messages.at(-1);
    if (!message || message.role !== "assistant") {
      throw new Error("The provider returned no assistant response.");
    }
    if (message.stopReason === "error" || message.stopReason === "aborted") {
      throw new Error(message.errorMessage ?? "The provider request failed.");
    }
    if (!message.content.some((block) => block.type === "text" && block.text.trim())) {
      throw new Error("The provider returned an empty response.");
    }
    return { scope: "inference" };
  } finally {
    signal.removeEventListener("abort", abort);
  }
}
