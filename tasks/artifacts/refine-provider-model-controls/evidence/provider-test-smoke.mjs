import { createServer } from "node:http";
import { writeFile } from "node:fs/promises";
import { existsSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { createHelperServer } from "../../../../MCPHelper/dist/helperServer.js";
import { CodexAuth } from "../../../../MCPHelper/dist/codexAuth.js";

const requests = [];
const observations = [];
const upstream = createServer(async (req, res) => {
  let raw = "";
  for await (const chunk of req) raw += chunk;
  const body = raw ? JSON.parse(raw) : undefined;
  requests.push({ path: req.url, model: body?.model, maxTokens: body?.max_tokens, tools: body?.tools?.length ?? 0 });
  if (req.headers.authorization === "Bearer bad-key") {
    res.writeHead(401, { "content-type": "application/json" });
    res.end(JSON.stringify({ error: { message: "Diagnostic key rejected", type: "authentication_error" } }));
  } else if (req.url === "/v1/models/image-probe") {
    res.writeHead(200, { "content-type": "application/json" });
    res.end(JSON.stringify({ id: "image-probe", object: "model" }));
  } else if (req.url === "/v1/chat/completions") {
    res.writeHead(200, { "content-type": "text/event-stream" });
    for (const chunk of [
      { id: "probe", object: "chat.completion.chunk", created: 1, model: body.model, choices: [{ index: 0, delta: { role: "assistant", content: "OK" }, finish_reason: null }] },
      { id: "probe", object: "chat.completion.chunk", created: 1, model: body.model, choices: [{ index: 0, delta: {}, finish_reason: "stop" }] },
    ]) res.write(`data: ${JSON.stringify(chunk)}\n\n`);
    res.end("data: [DONE]\n\n");
  } else if (req.url === "/v1/messages") {
    res.writeHead(200, { "content-type": "text/event-stream" });
    const events = [
      { type: "message_start", message: { id: "probe", type: "message", role: "assistant", content: [], model: body.model, stop_reason: null, stop_sequence: null, usage: { input_tokens: 1, output_tokens: 0 } } },
      { type: "content_block_start", index: 0, content_block: { type: "text", text: "" } },
      { type: "content_block_delta", index: 0, delta: { type: "text_delta", text: "OK" } },
      { type: "content_block_stop", index: 0 },
      { type: "message_delta", delta: { stop_reason: "end_turn", stop_sequence: null }, usage: { output_tokens: 1 } },
      { type: "message_stop" },
    ];
    for (const event of events) res.write(`event: ${event.type}\ndata: ${JSON.stringify(event)}\n\n`);
    res.end();
  } else {
    res.writeHead(404, { "content-type": "application/json" });
    res.end(JSON.stringify({ error: { message: "Diagnostic endpoint not found" } }));
  }
});
await new Promise(resolve => upstream.listen(0, "127.0.0.1", resolve));
const baseURL = `http://127.0.0.1:${upstream.address().port}`;
const credentialPath = join(homedir(), "Library/Application Support/Seahorse/Codex/auth.json");
const auth = new CodexAuth(credentialPath);
const helper = createHelperServer({
  mcpEnabled: false, mcpToken: "", internalToken: "diagnostic-internal", codexAuth: auth,
  bridge: { call: async () => { throw new Error("Collection access is forbidden in this diagnostic"); } },
  agentRuntime: { prompt: async () => { throw new Error("Shared sessions are forbidden in this diagnostic"); }, confirm: async () => ({ answer: "", bookmarkIds: [] }) },
  codexImageGenerator: { generate: async () => { throw new Error("Image generation is forbidden in this diagnostic"); } },
});
await new Promise(resolve => helper.listen(0, "127.0.0.1", resolve));
const endpoint = `http://127.0.0.1:${helper.address().port}/agent/providers/test`;
async function observe(scenario, configuration, purpose = "agent", authorization = "Bearer diagnostic-internal") {
  const response = await fetch(endpoint, {
    method: "POST", headers: { authorization, "content-type": "application/json" },
    body: JSON.stringify({ configuration, purpose }), signal: AbortSignal.timeout(40_000),
  });
  observations.push({ scenario, status: response.status, body: await response.json() });
}
try {
  await observe("OpenAI 草稿文本请求", { provider: "openai-compatible", apiBaseURL: `${baseURL}/v1`, apiToken: "demo-key", model: "draft-model" });
  await observe("Anthropic 草稿文本请求", { provider: "claude-compatible", apiBaseURL: baseURL, apiToken: "demo-key", model: "anthropic-draft" });
  await observe("错误凭据", { provider: "openai-compatible", apiBaseURL: `${baseURL}/v1`, apiToken: "bad-key", model: "draft-model" });
  await observe("图片模型访问检查", { provider: "openai-compatible", apiBaseURL: `${baseURL}/v1`, apiToken: "demo-key", model: "image-probe" }, "imageGeneration");
  await observe("缺少本地认证", { provider: "openai-compatible", apiBaseURL: `${baseURL}/v1`, apiToken: "demo-key", model: "draft-model" }, "agent", "");
  if (process.env.SEAHORSE_PROBE_LIVE_CODEX === "1" && existsSync(credentialPath)) {
    await observe("实际 Codex 账号最小文本请求", { provider: "openai-codex", model: "gpt-6.2-sol" });
  }
  const report = { observations, localUpstreamRequests: requests, limitation: "兼容提供方使用本地诊断服务；仅显式启用时调用真实 Codex；不保存应用配置、不访问资料库、不生成图片、未运行单元测试。" };
  await writeFile(new URL("./provider-test-smoke.json", import.meta.url), JSON.stringify(report, null, 2) + "\n");
  console.log(JSON.stringify(report, null, 2));
} finally {
  await Promise.all([new Promise(resolve => helper.close(resolve)), new Promise(resolve => upstream.close(resolve))]);
}
