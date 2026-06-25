import { expect, test } from "@playwright/test";

declare global {
  interface Window {
    __copiedText?: string;
  }
}

async function mockApi(page, options = {}) {
  const askRoute = options.askRoute ?? "**/v2/ask";
  const askStatus = options.askStatus ?? 200;
  const askBody =
    options.askBody ?? {
      answer: "The architecture optimizes for low-cost, observable serverless delivery.",
      citations: [
        {
          document_id: "doc-1",
          snippet: "Serverless, visible, and built to be operated.",
          score: 0.92,
          metadata: { title: "Architecture note" }
        }
      ],
      latency_ms: 87,
      model_id: "amazon.nova-pro-v1:0"
    };

  await page.route("**/upload", async (route) => {
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        documentId: "doc-123",
        bucket: "asksomething-documents",
        s3Key: "uploads/doc-123/brief.txt",
        message: "Upload successful."
      })
    });
  });

  await page.route(askRoute, async (route) => {
    await route.fulfill({
      status: askStatus,
      contentType: "application/json",
      body: JSON.stringify(askBody)
    });
  });

  if (options.feedbackStatus !== null) {
    await page.route("**/feedback", async (route) => {
      await route.fulfill({
        status: options.feedbackStatus ?? 200,
        contentType: "application/json",
        body: JSON.stringify(
          options.feedbackBody ?? {
            messageId: "msg-1",
            message: "Feedback sent."
          }
        )
      });
    });
  }

  await page.addInitScript(() => {
    const clipboard = {
      writeText: async (text) => {
        window.__copiedText = text;
      }
    };
    Object.defineProperty(navigator, "clipboard", {
      configurable: true,
      value: clipboard
    });
  });
}

test("landing page renders and keeps the main copy visible on desktop", async ({ page }) => {
  await mockApi(page);
  await page.goto("/");

  await expect(page.locator(".brand-badge")).toHaveText("asksomething");
  await expect(page.getByRole("heading", { name: /Ask the corpus\./ })).toBeVisible();
  await expect(page.getByRole("link", { name: "Start asking" })).toBeVisible();
  await expect(page.getByRole("heading", { name: "Ask with attached documents" })).toBeVisible();
});

test("mobile layout does not overflow the viewport", async ({ page }) => {
  await mockApi(page);
  await page.setViewportSize({ width: 390, height: 844 });
  await page.goto("/");

  const hasHorizontalOverflow = await page.evaluate(
    () => document.documentElement.scrollWidth > window.innerWidth
  );

  await expect(page.getByRole("heading", { name: "Ask with attached documents" })).toBeVisible();
  expect(hasHorizontalOverflow).toBe(false);
});

test("upload, ask, and history flow works end to end", async ({ page }) => {
  await mockApi(page);
  await page.goto("/");

  await page.setInputFiles("#document-upload", {
    name: "brief.txt",
    mimeType: "text/plain",
    buffer: Buffer.from("Architecture note for the knowledge base.")
  });

  await expect(page.locator("#ask-workspace").getByText("brief.txt")).toBeVisible();
  await expect(page.locator(".toast-success")).toContainText("Documents ready");

  await page.getByLabel("Question").fill("What does this architecture optimize for?");
  await page.getByRole("button", { name: "Run query" }).click();

  await expect(page.getByText("The architecture optimizes for low-cost, observable serverless delivery.")).toBeVisible();
  await expect(page.locator(".citation-panel .citation-doc")).toHaveText("doc-1");
  await expect(
    page.locator(".history-panel").getByText("What does this architecture optimize for?", { exact: true })
  ).toBeVisible();
});

test("error toast exposes copyable details", async ({ page }) => {
  await mockApi(page, {
    askStatus: 502,
    askBody: {
      error: {
        code: "ask_error",
        message: "Request failed with 502"
      }
    }
  });
  await page.goto("/");

  await page.getByLabel("Question").fill("Why did this fail?");
  await page.getByRole("button", { name: "Run query" }).click();

  await expect(page.getByText("Query failed")).toBeVisible();
  await expect(page.getByRole("button", { name: "Copy error" })).toBeVisible();
  await page.getByRole("button", { name: "Copy error" }).click();

  const copied = await page.evaluate(() => window.__copiedText ?? "");
  expect(copied).toContain("Request failed with 502");
});

test("feedback form sends a backend request and clears the field", async ({ page }) => {
  const requests = [];
  await mockApi(page, {
    askBody: { answer: "ok", citations: [], latency_ms: 1, model_id: "model" },
    feedbackStatus: null
  });
  await page.route("**/feedback", async (route) => {
    const payload = route.request().postDataJSON();
    requests.push(payload);
    await route.fulfill({
      status: 200,
      contentType: "application/json",
      body: JSON.stringify({
        messageId: "msg-1",
        message: "Feedback sent."
      })
    });
  });
  await page.goto("/");

  await page.getByLabel("Message").fill("The layout feels clear on mobile.");
  await page.getByRole("button", { name: "Send feedback" }).click();

  await expect(page.getByText("Feedback sent")).toBeVisible();
  await expect(page.getByLabel("Message")).toHaveValue("");
  expect(requests).toHaveLength(1);
  expect(requests[0]).toMatchObject({
    message: "The layout feels clear on mobile.",
    subject: "asksomething website feedback"
  });
  expect(requests[0].page_url).toContain("http://127.0.0.1:4173");
});
