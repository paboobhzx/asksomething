#!/usr/bin/env node
import assert from "node:assert/strict";

const baseUrl = process.env.API_BASE_URL ?? process.env.ASKSOMETHING_API_BASE_URL;
if (!baseUrl) {
  throw new Error("Set API_BASE_URL before running the smoke checks.");
}

const timeoutMs = Number.parseInt(process.env.API_SMOKE_TIMEOUT_MS ?? "30000", 10);

async function requestJson(path, payload, expectedStatus = 200) {
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), timeoutMs);
  try {
    const response = await fetch(new URL(path, baseUrl), {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify(payload),
      signal: controller.signal
    });

    const text = await response.text();
    let body;
    try {
      body = text ? JSON.parse(text) : {};
    } catch {
      body = { raw: text };
    }

    assert.equal(
      response.status,
      expectedStatus,
      `${path} returned ${response.status}: ${JSON.stringify(body)}`
    );

    return body;
  } finally {
    clearTimeout(timeout);
  }
}

function buildQuestionPayload(routeName) {
  return {
    question: `Smoke test for ${routeName}`,
    session_id: `smoke-${routeName}-${Date.now()}`,
    filters: {
      tags: ["smoke", "ci"]
    },
    attachments: [
      {
        name: "smoke.txt",
        type: "text/plain",
        sizeLabel: "27 B",
        preview: "Smoke document for ask endpoints.",
        documentId: "doc-smoke",
        bucket: "asksomething-documents",
        s3Key: "uploads/doc-smoke/smoke.txt"
      }
    ]
  };
}

async function main() {
  const upload = await requestJson("/upload", {
    filename: "smoke.txt",
    contentType: "text/plain",
    language: "en",
    file: Buffer.from("Smoke document for asksomething.").toString("base64")
  });

  assert.match(upload.documentId, /^[a-f0-9-]+$/i);
  assert.equal(typeof upload.bucket, "string");
  assert.equal(typeof upload.s3Key, "string");

  const v1 = await requestJson("/v1/ask", buildQuestionPayload("v1"));
  const v2 = await requestJson("/v2/ask", buildQuestionPayload("v2"));

  for (const [routeName, result] of [
    ["/v1/ask", v1],
    ["/v2/ask", v2]
  ]) {
    assert.equal(typeof result.answer, "string", `${routeName} missing answer`);
    assert.ok(result.answer.length > 0, `${routeName} returned an empty answer`);
    assert.equal(typeof result.latency_ms, "number", `${routeName} missing latency_ms`);
    assert.equal(typeof result.model_id, "string", `${routeName} missing model_id`);
    assert.ok(Array.isArray(result.citations), `${routeName} missing citations array`);
  }

  const feedback = await requestJson("/feedback", {
    subject: "asksomething smoke test",
    message: "Smoke test feedback",
    page_url: `${baseUrl.replace(/\/$/, "")}/`
  });

  assert.equal(typeof feedback.messageId, "string");
  assert.equal(feedback.message, "Feedback sent.");

  console.log(
    JSON.stringify(
      {
        ok: true,
        baseUrl,
        upload: {
          documentId: upload.documentId,
          bucket: upload.bucket
        },
        ask: {
          v1: { latency_ms: v1.latency_ms, model_id: v1.model_id },
          v2: { latency_ms: v2.latency_ms, model_id: v2.model_id }
        },
        feedback: { messageId: feedback.messageId }
      },
      null,
      2
    )
  );
}

main().catch((error) => {
  console.error(error instanceof Error ? error.stack ?? error.message : String(error));
  process.exitCode = 1;
});
