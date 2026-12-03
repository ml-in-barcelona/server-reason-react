import assert from "node:assert/strict";
import { spawn } from "node:child_process";
import { chmod, copyFile, mkdir, mkdtemp, readdir, symlink } from "node:fs/promises";
import { existsSync } from "node:fs";
import { createServer } from "node:net";
import os from "node:os";
import path from "node:path";
import { fileURLToPath } from "node:url";
import { chromium } from "playwright";

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, "../../../..");
const buildDir = path.resolve(root, process.env.ROUTER_E2E_BUILD_DIR ?? "_build");
const serverExe = path.join(buildDir, "default/demo/server/server.exe");
const only = process.env.ROUTER_E2E_ONLY;

async function chromiumPath() {
  if (process.env.ROUTER_E2E_CHROMIUM) return process.env.ROUTER_E2E_CHROMIUM;
  const bundled = chromium.executablePath();
  if (existsSync(bundled)) return bundled;
  const cache = path.join(os.homedir(), ".cache/ms-playwright");
  const revisions = (await readdir(cache).catch(() => []))
    .filter((name) => /^chromium-\d+$/.test(name))
    .sort((a, b) => Number(b.split("-")[1]) - Number(a.split("-")[1]));
  for (const revision of revisions) {
    const candidate = path.join(cache, revision, "chrome-linux64/chrome");
    if (existsSync(candidate)) return candidate;
  }
  throw new Error("no Chromium found: run `npx playwright install chromium` or set ROUTER_E2E_CHROMIUM");
}

function freePort() {
  return new Promise((resolve, reject) => {
    const server = createServer();
    server.once("error", reject);
    server.listen(0, "127.0.0.1", () => {
      const { port } = server.address();
      server.close(() => resolve(port));
    });
  });
}

async function startServer() {
  if (!existsSync(serverExe)) throw new Error(`missing ${serverExe}: build the demo first`);
  const runDir = await mkdtemp(path.join(os.tmpdir(), "router-e2e-"));
  await mkdir(path.join(runDir, "demo/server/db"), { recursive: true });
  await copyFile(path.join(root, "demo/server/db/notes.json"), path.join(runDir, "demo/server/db/notes.json"));
  const demoBuild = path.join(runDir, "_build/default/demo");
  await mkdir(path.join(demoBuild, "server"), { recursive: true });
  await mkdir(path.join(demoBuild, "client"), { recursive: true });
  const runExe = path.join(demoBuild, "server/server.exe");
  await copyFile(serverExe, runExe);
  await chmod(runExe, 0o755);
  await symlink(path.join(buildDir, "default/demo/output.css"), path.join(demoBuild, "output.css"));
  await symlink(path.join(buildDir, "default/demo/client/dist"), path.join(demoBuild, "client/dist"));
  const port = await freePort();
  const child = spawn(runExe, [], {
    cwd: runDir,
    env: { ...process.env, PORT: String(port), SERVER_INTERFACE: "127.0.0.1" },
    stdio: ["ignore", "pipe", "pipe"],
  });
  let log = "";
  child.stdout.on("data", (chunk) => (log += chunk));
  child.stderr.on("data", (chunk) => (log += chunk));
  const origin = `http://127.0.0.1:${port}`;
  for (let attempt = 0; attempt < 100; attempt++) {
    try {
      await fetch(`${origin}/demo/router`);
      return { origin, stop: () => child.kill(), log: () => log };
    } catch {
      await new Promise((resolve) => setTimeout(resolve, 100));
    }
  }
  child.kill();
  throw new Error(`the demo server did not start:\n${log}`);
}

function watch(page) {
  const requests = [];
  const console = [];
  page.on("request", (request) => {
    const headers = request.headers();
    requests.push({
      url: new URL(request.url()).pathname + new URL(request.url()).search,
      document: request.resourceType() === "document",
      rsc: (headers.accept ?? "").includes("application/react.component"),
      prefetch: headers["router-prefetch"] ?? null,
    });
  });
  const failed = [];
  page.on("response", (response) => {
    if (response.status() >= 400) failed.push(`${response.status()} ${new URL(response.url()).pathname}`);
  });
  page.on("console", (message) => {
    if (message.type() === "error" || message.type() === "warning") console.push(message.text());
  });
  return {
    requests,
    failed,
    console,
    since(mark) {
      return requests.slice(mark);
    },
    mark() {
      return requests.length;
    },
  };
}

async function ready(page, selector) {
  await page.waitForFunction(
    (selector) => {
      const element = document.querySelector(selector);
      return (
        element &&
        Object.keys(element).some((key) => key.startsWith("__reactFiber")) &&
        document.querySelector("[data-router-announcer]") !== null
      );
    },
    selector,
    { timeout: 15_000 },
  );
}

const reactConsole = (net) => net.console.filter((text) => !text.startsWith("Failed to load resource"));
const absenceWindow = (page) => page.waitForTimeout(500);
const scrollY = (page) => page.evaluate(() => window.scrollY);
const navigations = (requests, url) => requests.filter((r) => r.url === url && r.rsc && !r.prefetch);
const pathOf = (page) => new URL(page.url()).pathname;

async function scrollTo(page, y) {
  await page.evaluate((y) => window.scrollTo(0, y), y);
  await page.waitForFunction((y) => Math.round(window.scrollY) === y, y);
}

async function waitForScroll(page, y) {
  await page
    .waitForFunction((y) => Math.round(window.scrollY) === y, y, { timeout: 5_000 })
    .catch(() => null);
  return Math.round(await scrollY(page));
}

function prefetchOf(page, path, level) {
  return page.waitForResponse(
    (response) =>
      new URL(response.url()).pathname === path && response.request().headers()["router-prefetch"] === level,
  );
}

function prefetchEnd(page, path, level) {
  const predicate = (request) => new URL(request.url()).pathname === path && request.headers()["router-prefetch"] === level;
  return Promise.race(
    ["requestfinished", "requestfailed"].map((event) => page.waitForEvent(event, { predicate, timeout: 5_000 })),
  );
}

const clickWithoutHover = (page, selector) => page.$eval(selector, (element) => element.click());

const closeGate = (page) =>
  page.evaluate(() => {
    window.routerE2eRendered = null;
    window.routerE2eGate = null;
  });
const renderedInTransition = (page, name) =>
  page.waitForFunction((name) => window.routerE2eRendered === name, name, { timeout: 5_000 });
const releaseGate = (page) => page.evaluate(() => window.routerE2eRelease());

const checks = [];
const check = (name, run) => checks.push({ name, run });

check("link click navigates without a document request", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router`);
  await ready(page, 'a[href="/demo/router/1"]');
  const mark = net.mark();
  await page.click('a[href="/demo/router/1"]');
  await page.waitForURL(`${origin}/demo/router/1`);
  await page.waitForFunction(() => document.querySelector("main")?.innerText.includes("Our markdown parser is poor"));
  const after = net.since(mark);
  assert.equal(after.filter((r) => r.document).length, 0, "a document request was made");
  assert.equal(navigations(after, "/demo/router/1").length, 1, "expected one navigation request");
  return `navigation requests: ${navigations(after, "/demo/router/1").length}, documents: 0`;
});

check("a render error after a client navigation shows the error boundary", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-crash");
  await page.click(".link-crash");
  await page.waitForURL(`${origin}/demo/router/e2e/crash`);
  await page.waitForFunction(() =>
    document.querySelector("main")?.innerText.includes("The requested note could not be loaded."),
  );
  assert.ok(await page.$(".layout-long"), "the layout around the boundary is gone");
  await page.click(".layout-long");
  await page.waitForSelector("#e2e-long");
  assert.equal(pathOf(page), "/demo/router/e2e/long");
  return "boundary shown inside the layout, next navigation renders the page";
});

check("a render error in a transition shows the error boundary and ends the pending state", async ({ browser, origin }) =>
  withReducedMotion(browser, async (page) => {
    await page.goto(`${origin}/demo/router/e2e`);
    await ready(page, ".link-crash");
    await page.click(".link-crash");
    await page.waitForURL(`${origin}/demo/router/e2e/crash`);
    await page.waitForFunction(() =>
      document.querySelector("main")?.innerText.includes("The requested note could not be loaded."),
    );
    await absenceWindow(page);
    const pending = await page.evaluate(() => document.querySelectorAll("a.link-pending").length);
    assert.equal(pending, 0, "pending classes stayed after the boundary was shown");
    await page.click(".layout-long");
    await page.waitForSelector("#e2e-long");
    assert.equal(pathOf(page), "/demo/router/e2e/long");
    return `boundary shown, pending classes ${pending}, next navigation renders the page`;
  }),
);

check("plain anchor to a route is intercepted", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#plain-route");
  const mark = net.mark();
  await page.click("#plain-route");
  await page.waitForSelector("#e2e-long");
  const after = net.since(mark);
  assert.equal(after.filter((r) => r.document).length, 0, "a document request was made");
  assert.equal(pathOf(page), "/demo/router/e2e/long");
  return `navigation requests: ${navigations(after, "/demo/router/e2e/long").length}, documents: 0`;
});

check("plain anchor to a URL without a route loads in full at once", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#plain-missing");
  const mark = net.mark();
  const response = page.waitForResponse((r) => new URL(r.url()).pathname === "/demo/router/e2e/missing.txt");
  await page.click("#plain-missing");
  await response;
  await page.waitForURL(`${origin}/demo/router/e2e/missing.txt`);
  const toMissing = net.since(mark).filter((r) => r.url === "/demo/router/e2e/missing.txt");
  assert.deepEqual(
    toMissing.map((r) => (r.document ? "document" : r.rsc ? "rsc" : "other")),
    ["document"],
    "expected exactly one document request",
  );
  return "requests to missing.txt: [document]";
});

check("scroll restores on Back and Forward", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await scrollTo(page, 1500);
  await page.evaluate(() => document.querySelector(".long-back").click());
  await page.waitForSelector("#e2e-page");
  const onChecks = await waitForScroll(page, 0);
  await scrollTo(page, 700);
  await page.goBack();
  await page.waitForSelector("#e2e-long");
  const back = await waitForScroll(page, 1500);
  await page.goForward();
  await page.waitForSelector("#e2e-page");
  const forward = await waitForScroll(page, 700);
  assert.equal(onChecks, 0, "a new page did not start at the top");
  assert.equal(back, 1500, "Back did not restore the scroll position");
  assert.equal(forward, 700, "Forward did not restore the scroll position");
  return `new page ${onChecks}, Back ${back}, Forward ${forward}`;
});

check("scroll restores on Back after a reload", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await scrollTo(page, 1200);
  await page.evaluate(() => document.querySelector(".long-back").click());
  await page.waitForSelector("#e2e-page");
  await page.reload();
  await ready(page, "#plain-route");
  await page.goBack();
  await page.waitForSelector("#e2e-long");
  const back = await waitForScroll(page, 1200);
  assert.equal(back, 1200, "Back after a reload did not restore the scroll position");
  return `Back after reload ${back}`;
});

const panelTop = (page) => page.evaluate(() => Math.round(document.querySelector("#long-panel").scrollTop));

async function scrollPanel(page, y) {
  await page.evaluate((y) => document.querySelector("#long-panel").scrollTo(0, y), y);
  await page.waitForFunction((y) => Math.round(document.querySelector("#long-panel").scrollTop) === y, y);
}

async function waitForPanel(page, y) {
  await page
    .waitForFunction((y) => Math.round(document.querySelector("#long-panel")?.scrollTop) === y, y, { timeout: 5_000 })
    .catch(() => null);
  return panelTop(page);
}

check("scroll container restores on Back and after a reload", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await scrollPanel(page, 600);
  await page.evaluate(() => document.querySelector(".long-back").click());
  await page.waitForSelector("#e2e-page");
  await page.goBack();
  await page.waitForSelector("#e2e-long");
  const back = await waitForPanel(page, 600);
  await scrollPanel(page, 900);
  await page.evaluate(() => document.querySelector(".long-back").click());
  await page.waitForSelector("#e2e-page");
  await page.reload();
  await ready(page, "#plain-route");
  await page.goBack();
  await page.waitForSelector("#e2e-long");
  const afterReload = await waitForPanel(page, 900);
  await page.reload();
  await ready(page, ".long-back");
  const reloaded = await waitForPanel(page, 900);
  assert.equal(back, 600, "Back did not restore the container position");
  assert.equal(afterReload, 900, "Back after a reload did not restore the container position");
  assert.equal(reloaded, 900, "a reload did not restore the container position");
  return `Back ${back}, Back after reload ${afterReload}, reload ${reloaded}`;
});

check("reload paints the saved scroll position on its first frame", async ({ page, origin }) => {
  const cdp = await page.context().newCDPSession(page);
  await cdp.send("Emulation.setCPUThrottlingRate", { rate: 4 });
  await page.addInitScript(() =>
    requestAnimationFrame(() => {
      window.__firstFrame = Math.round(window.scrollY);
    }),
  );
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await scrollTo(page, 1500);
  await page.reload();
  await ready(page, ".long-back");
  const firstFrame = await page.evaluate(() => window.__firstFrame);
  const settled = await waitForScroll(page, 1500);
  assert.equal(firstFrame, 1500, "the reload painted another position before restoring");
  assert.equal(settled, 1500, "the reload did not keep the scroll position");
  return `first frame ${firstFrame}, settled ${settled}`;
});

check("navigate with resetScroll=false keeps the scroll position", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#refresh-in-place");
  await scrollTo(page, 1500);
  const response = page.waitForResponse(
    (r) => new URL(r.url()).pathname === "/demo/router/e2e" && r.request().headers()["router-prefetch"] === undefined,
  );
  await page.evaluate(() => document.querySelector("#refresh-in-place").click());
  await response;
  await absenceWindow(page);
  const kept = Math.round(await scrollY(page));
  await page.evaluate(() => document.querySelector("#navigate-current-revalidate").click());
  const reset = await waitForScroll(page, 0);
  assert.equal(kept, 1500, "the navigation reset the scroll position");
  assert.equal(reset, 0, "a default navigation did not scroll to the top");
  return `resetScroll=false ${kept}, default ${reset}`;
});

check("a search update that asks the server keeps the scroll with a hash in the URL", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e#section`);
  await ready(page, "#search-update");
  await scrollTo(page, 500);
  const mark = net.mark();
  await page.evaluate(() => document.querySelector("#search-update").click());
  await page.waitForURL(`${origin}/demo/router/e2e?text=identity#section`);
  await absenceWindow(page);
  const kept = Math.round(await scrollY(page));
  const asked = navigations(net.since(mark), "/demo/router/e2e?text=identity").length;
  await page.evaluate(() => document.querySelector("#navigate-hash").click());
  await page.waitForURL(`${origin}/demo/router/e2e#section`);
  await page
    .waitForFunction(() => Math.abs(document.querySelector("#section").getBoundingClientRect().top) <= 2, null, {
      timeout: 5_000,
    })
    .catch(() => null);
  const sectionTop = await page.evaluate(() => Math.round(document.querySelector("#section").getBoundingClientRect().top));
  assert.equal(asked, 1, "the search update did not ask the server");
  assert.equal(kept, 500, "the search update scrolled to the fragment");
  assert.ok(Math.abs(sectionTop) <= 2, `a navigate with a hash did not scroll to the fragment (top ${sectionTop})`);
  return `search update kept ${kept}, navigate with a hash put the section at ${sectionTop}`;
});

check("redirect is followed on the client", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-redirect");
  const length = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click("#navigate-redirect");
  await page.waitForSelector("#e2e-long");
  const after = net.since(mark);
  assert.equal(pathOf(page), "/demo/router/e2e/long");
  assert.equal(after.filter((r) => r.document).length, 0, "a document request was made");
  assert.equal(await page.evaluate(() => history.length), length + 1, "the redirect did not add one entry");
  return `requests: ${JSON.stringify(after.filter((r) => r.rsc && !r.prefetch).map((r) => r.url))}, history +1`;
});

check("server function redirect lands on the target", async ({ page, net, origin }) => {
  const redirects = [];
  page.on("response", (response) => {
    const href = response.headers()["router-redirect"];
    if (href) redirects.push([response.request().method(), new URL(response.url()).pathname, href]);
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#redirect-action");
  const length = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click("#redirect-action");
  await page.waitForSelector("#e2e-long");
  const after = net.since(mark);
  assert.equal(pathOf(page), "/demo/router/e2e/long");
  assert.equal(after.filter((r) => r.document).length, 0, "a document request was made");
  assert.deepEqual(redirects, [["POST", "/", "/demo/router/e2e/long"]]);
  assert.equal(await page.evaluate(() => history.length), length + 1, "the redirect was not a push");
  return `action responses ${JSON.stringify(redirects)}, navigation requests ${navigations(after, "/demo/router/e2e/long").length}, history +1`;
});

check("aria-current from useRoute and sameUrl after hydration, no hydration warnings", async ({ page, net, origin }) => {
  const response = await page.goto(`${origin}/demo/router/e2e`);
  const html = await response.text();
  await ready(page, ".link-self");
  await page.waitForLoadState("load");
  const self = await page.getAttribute(".link-self", "aria-current");
  const other = await page.getAttribute(".link-long", "aria-current");
  assert.match(html, /class="link-self"[^>]*aria-current="page"|aria-current="page"[^>]*class="link-self"/, "SSR did not render aria-current");
  assert.equal(self, "page");
  assert.equal(other, null);
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `self=${self}, other=${other}, console errors: []`;
});

check("live region announces the new title", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-long");
  const before = await page.textContent("[data-router-announcer]");
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  await page.waitForFunction(() => {
    const region = document.querySelector("[data-router-announcer]");
    return region && region.textContent !== "" && region.textContent === document.title;
  });
  const after = await page.textContent("[data-router-announcer]");
  const live = await page.getAttribute("[data-router-announcer]", "aria-live");
  assert.equal(before, "");
  assert.equal(live, "polite");
  return `region text "${after}" equals the title`;
});

check("view transitions set data-router-nav", async ({ page, origin }) => {
  await page.addInitScript(() => {
    window.__routerNav = [];
    new MutationObserver(() => {
      const value = document.documentElement?.getAttribute("data-router-nav");
      if (value) window.__routerNav.push(value);
    }).observe(document, { attributes: true, subtree: true, attributeFilter: ["data-router-nav"] });
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-long");
  const supported = await page.evaluate(() => typeof document.startViewTransition === "function");
  assert.ok(supported, "startViewTransition is not supported");
  const transitionDone = (count) =>
    page.waitForFunction(
      (count) => window.__routerNav.length === count && !document.documentElement.hasAttribute("data-router-nav"),
      count,
    );
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  await transitionDone(1);
  await page.goBack();
  await page.waitForSelector("#e2e-page");
  await transitionDone(2);
  const seen = await page.evaluate(() => window.__routerNav);
  assert.deepEqual(seen, ["push", "back"]);
  return `seen ${JSON.stringify(seen)}, removed after each transition`;
});

check("with view transitions navigate resolves after the new page renders", async ({ page, origin }) => {
  await page.addInitScript(() => {
    window.__heldUpdates = [];
    const start = Document.prototype.startViewTransition;
    Document.prototype.startViewTransition = function (update) {
      return start.call(this, () => new Promise((resolve) => window.__heldUpdates.push(() => resolve(update()))));
    };
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-current-revalidate");
  await page.click("#navigate-current-revalidate");
  await page.waitForFunction(() => window.__heldUpdates.length === 1);
  await page.waitForTimeout(300);
  const held = await page.textContent("#navigate-result");
  await page.evaluate(() => window.__heldUpdates.shift()());
  await page.waitForFunction(() => document.querySelector("#navigate-result").textContent.startsWith("committed"));
  const released = await page.textContent("#navigate-result");
  assert.equal(held, "pending", "navigate resolved before the view transition rendered the page");
  assert.equal(released, "committed /demo/router/e2e");
  return `while the update was held ${JSON.stringify(held)}, after ${JSON.stringify(released)}`;
});

check("blocker holds Back and proceed resumes it", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await page.click(".long-back");
  await ready(page, "#toggle-blocker");
  await page.click("#toggle-blocker");
  await page.waitForFunction(() => document.querySelector("#toggle-blocker").textContent === "Stop blocking");
  await page.evaluate(() => history.back());
  await page.waitForSelector("#blocker-proceed");
  await page.waitForFunction(() => location.pathname === "/demo/router/e2e");
  const state = await page.textContent("#blocker-state");
  const heldUrl = pathOf(page);
  await page.click("#blocker-proceed");
  await page.waitForSelector("#e2e-long");
  assert.equal(pathOf(page), "/demo/router/e2e/long");
  return `held at ${heldUrl} (${state}), after proceed ${pathOf(page)}`;
});

check("blocker cancel keeps the page and history", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await page.click(".long-back");
  await ready(page, "#toggle-blocker");
  await page.click("#toggle-blocker");
  await page.waitForFunction(() => document.querySelector("#toggle-blocker").textContent === "Stop blocking");
  await page.evaluate(() => history.back());
  await page.click("#blocker-cancel");
  await page.waitForFunction(() => document.querySelector("#blocker-state")?.textContent === "unblocked");
  assert.equal(pathOf(page), "/demo/router/e2e");
  await page.click("#toggle-blocker");
  await page.waitForFunction(() => document.querySelector("#toggle-blocker").textContent === "Block navigation");
  await page.evaluate(() => history.back());
  await page.waitForSelector("#e2e-long");
  return "after cancel the page stayed, and Back works once the blocker is off";
});

check("blocker asks before a reload", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#toggle-blocker");
  await page.click("#toggle-blocker");
  await page.waitForFunction(() => document.querySelector("#toggle-blocker").textContent === "Stop blocking");
  const dialog = page.waitForEvent("dialog", { timeout: 5_000 });
  const reload = page.reload().catch(() => null);
  const shown = await dialog;
  const type = shown.type();
  await shown.dismiss();
  await reload;
  assert.equal(type, "beforeunload");
  return `dialog ${type}`;
});

check("hover prefetches once and the click uses the cache", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-long");
  const mark = net.mark();
  const prefetched = prefetchEnd(page, "/demo/router/e2e/long", "intent");
  await page.hover(".link-long");
  await prefetched;
  await page.mouse.move(0, 0);
  await page.hover(".link-long");
  await absenceWindow(page);
  const prefetches = net.since(mark).filter((r) => r.url === "/demo/router/e2e/long" && r.prefetch);
  assert.deepEqual(prefetches.map((r) => r.prefetch), ["intent"], "expected one intent prefetch");
  const click = net.mark();
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  const after = net.since(click).filter((r) => r.url === "/demo/router/e2e/long");
  assert.equal(after.length, 0, "the click sent a request");
  return `prefetch headers ${JSON.stringify(prefetches.map((r) => r.prefetch))}, requests on click: 0`;
});

check("viewport prefetch", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-viewport");
  await page.waitForLoadState("load");
  const before = net.requests.filter((r) => r.url === "/demo/router/e2e/viewport").length;
  const prefetched = prefetchOf(page, "/demo/router/e2e/viewport", "viewport");
  await page.evaluate(() => document.querySelector(".link-viewport").scrollIntoView());
  await prefetched;
  const prefetches = net.requests.filter((r) => r.url === "/demo/router/e2e/viewport" && r.prefetch);
  assert.equal(before, 0, "the viewport link was prefetched before it was near the viewport");
  assert.deepEqual(prefetches.map((r) => r.prefetch), ["viewport"]);
  return `prefetch headers ${JSON.stringify(prefetches.map((r) => r.prefetch))}`;
});

check("refused prefetch is not asked again", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#plain-off");
  await page.hover(".link-off");
  await absenceWindow(page);
  const fromLink = net.requests.filter((r) => r.url === "/demo/router/e2e/off" && r.prefetch).length;
  const refused = prefetchOf(page, "/demo/router/e2e/off", "intent");
  await page.hover("#plain-off");
  const response = await refused;
  const status = [response.status(), response.headers()["router-prefetch-refused"] ?? null];
  await page.mouse.move(0, 0);
  await page.hover("#plain-off");
  await absenceWindow(page);
  const asked = net.requests.filter((r) => r.url === "/demo/router/e2e/off" && r.prefetch);
  assert.equal(fromLink, 0, "a Link to an Off route was prefetched");
  assert.deepEqual(status, [204, "off"]);
  assert.equal(asked.length, 1, "the refused URL was asked again");
  return `Link to Off route: 0 requests; plain anchor: 1 request, response ${JSON.stringify(status)}`;
});

check("Back reads the cache", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-long");
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  await page.click(".long-back");
  await page.waitForSelector("#e2e-page");
  const mark = net.mark();
  await page.goBack();
  await page.waitForSelector("#e2e-long");
  const after = net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document);
  assert.deepEqual(after, [], "Back sent a request");
  return "requests on Back: []";
});

check("a page reached by a patch renders from the cache with its scroll", async ({ page, net, origin }) => {
  const kinds = [];
  page.on("response", (response) => {
    const kind = response.headers()["router-response"];
    if (kind && !response.request().headers()["router-prefetch"]) kinds.push([new URL(response.url()).pathname, kind]);
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-long");
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  await page.click(".long-back");
  await page.waitForSelector("#e2e-page");
  await scrollTo(page, 900);
  await page.evaluate(() => document.querySelector(".link-long").click());
  await page.waitForSelector("#e2e-long");
  const mark = net.mark();
  await page.goBack();
  await page.waitForSelector("#e2e-page");
  const restored = await waitForScroll(page, 900);
  const parts = await page.$$eval("#plain-route, #toggle-blocker, .link-viewport", (elements) => elements.length);
  const after = net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document);
  assert.deepEqual(kinds, [["/demo/router/e2e/long", "full"], ["/demo/router/e2e", "patch"], ["/demo/router/e2e/long", "patch"]]);
  assert.deepEqual(after, [], "Back to a patched page sent a request");
  assert.equal(parts, 3, "the cached page is missing parts of the patched page");
  assert.equal(restored, 900, "the cached page did not restore its scroll position");
  await page.click("#toggle-blocker");
  await page.waitForFunction(() => document.querySelector("#toggle-blocker").textContent === "Stop blocking");
  return `responses ${JSON.stringify(kinds)}, requests on Back: [], scroll ${restored}, client component works`;
});

check("hash-only navigate sends no request and scrolls to the fragment", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-hash");
  const mark = net.mark();
  await page.click("#navigate-hash");
  await page.waitForURL(`${origin}/demo/router/e2e#section`);
  await page.waitForFunction(() => Math.abs(document.querySelector("#section").getBoundingClientRect().top) <= 2);
  const after = net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document);
  assert.deepEqual(after, [], "the hash change sent a request");
  return "requests: [], section at the top";
});

check("navigate to the current URL adds no entry and sends no request", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-current");
  const length = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click("#navigate-current");
  await page.waitForFunction(() => document.querySelector("#navigate-result").textContent.startsWith("committed"));
  const result = await page.textContent("#navigate-result");
  await page.click(".link-self");
  await page.click("#plain-self");
  await absenceWindow(page);
  const after = net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document);
  assert.equal(result, "committed /demo/router/e2e");
  assert.deepEqual(after, [], "navigating to the current URL sent a request");
  assert.equal(await page.evaluate(() => history.length), length, "navigating to the current URL added an entry");
  assert.equal(page.url(), `${origin}/demo/router/e2e`);
  return `navigate, Link and a plain anchor: ${result}, requests [], history +0`;
});

check("navigate to the current URL with revalidate navigates", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-current-revalidate");
  const length = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click("#navigate-current-revalidate");
  await page.waitForFunction(() => document.querySelector("#navigate-result").textContent.startsWith("committed"));
  const asked = navigations(net.since(mark), "/demo/router/e2e").length;
  assert.equal(asked, 1, "expected one navigation request");
  assert.equal(await page.evaluate(() => history.length), length + 1, "the navigation did not add one entry");
  return `navigation requests ${asked}, history +1`;
});

check("navigate to the committed URL cancels a pending navigation", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-current");
  let release;
  const held = new Promise((resolve) => (release = resolve));
  await page.route("**/demo/router/e2e/long", async (route) => {
    if (route.request().headers()["router-prefetch"]) return route.continue();
    await held;
    await route.continue().catch(() => null);
  });
  const mark = net.mark();
  const pending = page.waitForRequest(
    (request) =>
      new URL(request.url()).pathname === "/demo/router/e2e/long" && !request.headers()["router-prefetch"],
  );
  await page.evaluate(() => document.querySelector(".link-long").click());
  await pending;
  await page.evaluate(() => document.querySelector("#navigate-current").click());
  await page.waitForFunction(() => document.querySelector("#navigate-result").textContent.startsWith("committed"));
  release();
  await absenceWindow(page);
  const asked = navigations(net.since(mark), "/demo/router/e2e").length;
  assert.equal(asked, 1, "navigating back to the committed URL did not run");
  assert.equal(pathOf(page), "/demo/router/e2e");
  assert.ok((await page.$("#e2e-long")) === null, "the pending navigation committed");
  return `navigation requests to the committed URL ${asked}, stayed on the page`;
});

check("hook functions keep their identity across navigations and search updates", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#navigate-current-revalidate");
  await page.click("#search-update");
  await page.waitForURL(`${origin}/demo/router/e2e?text=identity`);
  await page.click("#navigate-current-revalidate");
  await page.waitForFunction(() => document.querySelector("#navigate-result").textContent.startsWith("committed"));
  await page.click("#rerender");
  await absenceWindow(page);
  const mounted = await page.textContent("#hook-identity");
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  await page.click(".layout-e2e");
  await page.waitForSelector("#hook-identity");
  await page.click("#toggle-blocker");
  await page.click(".link-long");
  await page.waitForFunction(() => document.querySelector("#blocker-state").textContent.startsWith("blocked"));
  await page.click("#rerender");
  await absenceWindow(page);
  const remounted = await page.textContent("#hook-identity");
  assert.equal(mounted, "stable", "after a search update and a navigation");
  assert.equal(remounted, "stable", "after leaving the page, coming back and holding a navigation");
  return `after a search update and a navigation: ${mounted}; after a remount and a held navigation: ${remounted}`;
});

check("server function invalidates the cache", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, 'a[href="/demo/router/0"]');
  await page.click('a[href="/demo/router/0"]');
  await page.waitForFunction(() => document.querySelector("main")?.innerText.includes("Lorem ipsum for markdown, exists"));
  await page.goBack();
  await ready(page, "#server-action");
  await page.click("#server-action");
  await page.waitForFunction(() => document.querySelector("#action-state")?.textContent === "done");
  const mark = net.mark();
  await page.goForward();
  await page.waitForFunction(() => document.querySelector("main")?.innerText.includes("Edited by the router checks"));
  const after = navigations(net.since(mark), "/demo/router/0");
  assert.equal(after.length, 1, "Forward did not ask the server after the server function");
  return `requests on Forward: ${after.length}`;
});

check("page form without JavaScript posts once and shows the change", async ({ browser, origin }) => {
  const context = await browser.newContext({ javaScriptEnabled: false });
  const page = await context.newPage();
  const exchanges = [];
  page.on("response", (response) => {
    if (new URL(response.url()).pathname === "/demo/router/e2e") {
      exchanges.push(`${response.request().method()} ${response.status()}`);
    }
  });
  try {
    await page.goto(`${origin}/demo/router/e2e`);
    const before = Number(await page.textContent("#visits"));
    await Promise.all([page.waitForNavigation(), page.click("#count-visit")]);
    const after = Number(await page.textContent("#visits"));
    const url = pathOf(page);
    await page.reload();
    const reloaded = Number(await page.textContent("#visits"));
    assert.equal(url, "/demo/router/e2e");
    assert.equal(after, before + 1, "the form post did not change the page");
    assert.equal(reloaded, after, "the reload posted again");
    assert.deepEqual(exchanges, ["GET 200", "POST 303", "GET 200", "GET 200"]);
    return `visits ${before} -> ${after}, after reload ${reloaded}, exchanges ${JSON.stringify(exchanges)}`;
  } finally {
    await context.close();
  }
});

check("layout links from useRoute move aria-current after a patch and a search update", async ({ page, net, origin }) => {
  const kinds = [];
  page.on("response", (response) => {
    const kind = response.headers()["router-response"];
    if (kind && !response.request().headers()["router-prefetch"]) kinds.push(kind);
  });
  const current = () =>
    page.evaluate(() => ({
      e2e: document.querySelector(".layout-e2e").getAttribute("aria-current"),
      long: document.querySelector(".layout-long").getAttribute("aria-current"),
    }));
  const expectCurrent = (expected) =>
    page.waitForFunction(
      (expected) =>
        document.querySelector(".layout-e2e").getAttribute("aria-current") === expected.e2e &&
        document.querySelector(".layout-long").getAttribute("aria-current") === expected.long,
      expected,
      { timeout: 5_000 },
    ).catch(() => null);
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".layout-long");
  await clickWithoutHover(page, ".link-long");
  await page.waitForSelector("#e2e-long");
  await clickWithoutHover(page, ".long-back");
  await page.waitForSelector("#e2e-page");
  await expectCurrent({ e2e: "page", long: null });
  const afterPatchBack = await current();
  await clickWithoutHover(page, ".link-long");
  await page.waitForSelector("#e2e-long");
  await expectCurrent({ e2e: null, long: "page" });
  const afterPatch = await current();
  await page.fill("#sidebar-search-input", "x");
  await page.waitForFunction(() => location.search.includes("text=x"));
  await expectCurrent({ e2e: null, long: null });
  const afterSearch = await current();
  assert.deepEqual(kinds, ["full", "patch", "patch", "full"], "the navigations were not patches, or the search update did not ask the server");
  assert.deepEqual(afterPatchBack, { e2e: "page", long: null });
  assert.deepEqual(afterPatch, { e2e: null, long: "page" });
  assert.deepEqual(afterSearch, { e2e: null, long: null });
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `responses ${JSON.stringify(kinds)}; after patch to /e2e ${JSON.stringify(afterPatchBack)}, after patch to /e2e/long ${JSON.stringify(afterPatch)}, after updateSearch ${JSON.stringify(afterSearch)}`;
});

check("a prefetch that finishes after an invalidation is not used", async ({ page, net, origin }) => {
  let release;
  const released = new Promise((resolve) => (release = resolve));
  let held = false;
  await page.route("**/demo/router/1", async (route) => {
    if (!route.request().headers()["router-prefetch"]) return route.continue();
    held = true;
    const response = await route.fetch();
    await released;
    await route.fulfill({ response }).catch(() => null);
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#server-action-1");
  const prefetchStarted = page.waitForRequest(
    (request) => new URL(request.url()).pathname === "/demo/router/1" && request.headers()["router-prefetch"],
  );
  await page.hover('a[href="/demo/router/1"]');
  await prefetchStarted;
  await page.click("#server-action-1");
  await page.waitForFunction(() => document.querySelector("#action-state")?.textContent === "done");
  release();
  await page.waitForTimeout(0);
  const mark = net.mark();
  await page.click('a[href="/demo/router/1"]');
  await page.waitForFunction(() => document.querySelector("main")?.innerText.includes("Edited note 1"), null, { timeout: 10_000 });
  const asked = navigations(net.since(mark), "/demo/router/1").length;
  assert.ok(held, "the prefetch was not held");
  assert.equal(asked, 1, "the click did not ask the server");
  return `late prefetch held and released after the server function; the click asked the server (${asked}) and shows "Edited note 1"`;
});

check("error pages are not cached", async ({ page, net, origin }) => {
  const statuses = [];
  page.on("response", (response) => {
    if (new URL(response.url()).pathname === "/demo/router/999" && response.headers()["router-response"]) {
      statuses.push([response.request().headers()["router-prefetch"] ?? "navigation", response.status()]);
    }
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#plain-missing-note");
  const prefetched = prefetchEnd(page, "/demo/router/999", "intent");
  await page.hover("#plain-missing-note");
  await prefetched;
  const click = net.mark();
  await page.click("#plain-missing-note");
  await page.waitForFunction(() => document.querySelector("main")?.innerText.includes("No route matches this location") || document.querySelector("main")?.innerText.includes("could not be loaded"));
  const onClick = navigations(net.since(click), "/demo/router/999").length;
  await page.goBack();
  await page.waitForSelector("#e2e-page");
  const pop = net.mark();
  await page.goForward();
  await page.waitForURL(`${origin}/demo/router/999`);
  await page.waitForFunction(() => !document.querySelector("#e2e-page"));
  await page.waitForResponse((r) => new URL(r.url()).pathname === "/demo/router/999").catch(() => null);
  const onForward = navigations(net.since(pop), "/demo/router/999").length;
  assert.equal(onClick, 1, "the click used a cached error page");
  assert.equal(onForward, 1, "Forward used a cached error page");
  return `responses ${JSON.stringify(statuses)}; navigation requests on click ${onClick}, on Forward ${onForward}`;
});

check("a script URL in Router-Redirect is refused", async ({ page, origin }) => {
  const dialogs = [];
  page.on("dialog", async (dialog) => {
    dialogs.push(dialog.message());
    await dialog.dismiss();
  });
  await page.route("**/", async (route) => {
    const request = route.request();
    if (request.method() !== "POST" || !request.headers()["action_id"]) return route.continue();
    const response = await route.fetch();
    await route.fulfill({ response, headers: { ...response.headers(), "router-redirect": "javascript:window.__routerPwned=1;alert(1)" } });
  });
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#redirect-action");
  const before = page.url();
  const answered = page.waitForResponse((r) => r.request().method() === "POST" && new URL(r.url()).pathname === "/");
  await page.click("#redirect-action");
  const response = await answered;
  await absenceWindow(page);
  const pwned = await page.evaluate(() => window.__routerPwned ?? null);
  assert.equal(response.headers()["router-redirect"], "javascript:window.__routerPwned=1;alert(1)");
  assert.equal(pwned, null, "the script ran");
  assert.deepEqual(dialogs, [], "an alert opened");
  assert.equal(page.url(), before, "the page navigated");
  return `header ${JSON.stringify(response.headers()["router-redirect"])}, script did not run, URL unchanged`;
});

check("a failed navigation reaches Provider onNavigationError", async ({ page, origin }) => {
  await page.route("**/demo/router/1", async (route) => {
    if (!(route.request().headers().accept ?? "").includes("application/react.component")) return route.continue();
    const response = await route.fetch();
    await route.fulfill({ response, headers: { ...response.headers(), "router-response": "bogus" } });
  });
  await page.goto(`${origin}/demo/router`);
  await ready(page, 'a[href="/demo/router/1"]');
  await page.click('a[href="/demo/router/1"]');
  await page.waitForFunction(() => (window.__routerNavigationErrors ?? []).length > 0, null, { timeout: 5_000 });
  const errors = await page.evaluate(() => window.__routerNavigationErrors);
  assert.equal(errors.length, 1, "expected one navigation error");
  assert.equal(new URL(errors[0].target, origin).pathname, "/demo/router/1");
  assert.equal(errors[0].recovery, "stay-on-page");
  assert.equal(pathOf(page), "/demo/router");
  return `error: ${errors[0].message}, recovery ${errors[0].recovery}`;
});

check("a shallow entry with a malformed pair stays on the client", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#e2e-page");
  await page.evaluate(() => history.pushState(history.state, "", "/demo/router/e2e?text=%FF"));
  await page.evaluate(() => history.back());
  await page.waitForFunction(() => location.search === "");
  const mark = net.mark();
  await page.evaluate(() => history.forward());
  await page.waitForFunction(() => location.search === "?text=%FF");
  await absenceWindow(page);
  const asked = navigations(net.since(mark), "/demo/router/e2e?text=%FF").length;
  const kept = (await page.$("#e2e-page")) !== null;
  const documentResponse = await page.goto(`${origin}/demo/router/e2e?text=%FF`);
  assert.equal(asked, 0, "the client asked the server");
  assert.ok(kept, "the client left the page");
  assert.equal(documentResponse.status(), 200);
  return `navigation requests ${asked}, page kept, document load status ${documentResponse.status()}`;
});

check("a slow page keeps the old page interactive and marks the pending link", async ({ browser, origin }) => {
  const context = await browser.newContext({ viewport: { width: 1280, height: 720 }, reducedMotion: "reduce" });
  const page = await context.newPage();
  const net = watch(page);
  try {
    return await slowPage({ page, net, origin });
  } finally {
    await context.close();
  }
});

async function slowPage({ page, net, origin }) {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-slow");
  let sawFallback = false;
  await page.exposeFunction("routerSawFallback", () => (sawFallback = true));
  await page.evaluate(() => {
    new MutationObserver(() => {
      if (document.body.innerText.includes("Loading...")) window.routerSawFallback();
    }).observe(document.body, { childList: true, subtree: true, characterData: true });
  });
  await closeGate(page);
  await page.click(".link-slow");
  await page.waitForSelector(".link-slow.link-pending", { timeout: 5_000 });
  await renderedInTransition(page, "slow");
  await page.waitForFunction(() => document.querySelector("#slow-pending")?.textContent === "pending");
  await page.click("#pending-click");
  await page.waitForFunction(() => document.querySelector("#pending-click")?.textContent === "Clicked 1");
  const duringOld = await page.evaluate(() => ({
    page: document.querySelector("#e2e-page") !== null,
    slow: document.querySelector("#e2e-slow") !== null,
    pending: Array.from(document.querySelectorAll("a.link-pending"), (a) => a.classList[0]).sort(),
  }));
  await releaseGate(page);
  await page.waitForSelector("#e2e-slow", { timeout: 10_000 });
  const after = await page.evaluate(() => ({
    pending: document.querySelectorAll("a.link-pending").length,
    page: document.querySelector("#e2e-page") !== null,
  }));
  assert.equal(pathOf(page), "/demo/router/e2e/slow");
  assert.deepEqual(
    duringOld,
    { page: true, slow: false, pending: ["layout-e2e-subtree", "link-slow"] },
    "the old page was not kept while pending, or the wrong links were pending",
  );
  assert.equal(sawFallback, false, "the root loading fallback replaced the old page");
  assert.deepEqual(after, { pending: 0, page: false }, "pending classes stayed after the commit");
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `while pending ${JSON.stringify(duringOld)}, fallback shown ${sawFallback}, after ${JSON.stringify(after)}`;
}

check("links with underPath and sameUrl match the path and the paths below it", async ({ page, net, origin }) => {
  const state = () =>
    page.evaluate(() => ({
      subtree: document.querySelector(".layout-e2e-subtree").getAttribute("aria-current"),
      url: document.querySelector(".layout-e2e").getAttribute("aria-current"),
    }));
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".layout-e2e-subtree");
  const onChecks = await state();
  const hook = await page.textContent("#checks-active");
  await page.click(".link-long");
  await page.waitForSelector("#e2e-long");
  await page.waitForFunction(() => document.querySelector(".layout-e2e").getAttribute("aria-current") === null);
  const below = await state();
  await page.goto(`${origin}/demo/router`);
  await ready(page, ".layout-e2e-subtree");
  const outside = await state();
  assert.deepEqual(onChecks, { subtree: "page", url: "page" });
  assert.equal(hook, "active");
  assert.deepEqual(below, { subtree: "page", url: null }, "the subtree link was not current below its path");
  assert.deepEqual(outside, { subtree: null, url: null });
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `on /e2e ${JSON.stringify(onChecks)} hook ${hook}; on /e2e/long ${JSON.stringify(below)}; on / ${JSON.stringify(outside)}`;
});

function responseKinds(page) {
  const kinds = [];
  page.on("response", (response) => {
    const kind = response.headers()["router-response"];
    if (kind && !response.request().headers()["router-prefetch"]) kinds.push(kind);
  });
  return kinds;
}

async function clickHref(page, href) {
  await page.evaluate((href) => {
    const anchor = document.createElement("a");
    anchor.href = href;
    anchor.textContent = href;
    document.querySelector("#e2e-search").append(anchor);
    anchor.click();
  }, href);
}

check("a change of route search answers a patch, a change of root search a full response", async ({ page, net, origin }) => {
  const kinds = responseKinds(page);
  await page.goto(`${origin}/demo/router/e2e/search?view=v1`);
  await ready(page, "#navigate-view");
  await page.click("#navigate-view");
  await page.waitForFunction(() => document.querySelector("#server-view")?.textContent === "v2");
  await clickHref(page, "/demo/router/e2e/search?view=v3");
  await page.waitForFunction(() => document.querySelector("#server-view")?.textContent === "v3");
  await clickHref(page, "/demo/router/e2e/search?text=z&view=v3");
  await page.waitForFunction(() => location.search.includes("text=z"));
  await absenceWindow(page);
  assert.deepEqual(
    kinds,
    ["full", "patch", "full"],
    "expected full for the first navigation, a patch for the route search change, full for the root search change",
  );
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `responses ${JSON.stringify(kinds)}`;
});

check("navigate that changes only shallow search keys sends no request", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/search?view=v1`);
  await ready(page, "#navigate-panel");
  const before = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click("#navigate-panel");
  await page.waitForFunction(() => document.querySelector("#client-panel")?.textContent === "p1");
  const url = new URL(page.url());
  const afterPush = await page.evaluate(() => history.length);
  await page.goBack();
  await page.waitForFunction(() => document.querySelector("#client-panel")?.textContent === "none");
  await absenceWindow(page);
  const requests = net.since(mark).filter((r) => r.rsc || r.document);
  assert.equal(url.pathname + url.search, "/demo/router/e2e/search?panel=p1&view=v1");
  assert.equal(afterPush - before, 1, "the shallow navigate did not add one entry");
  assert.deepEqual(requests, [], "the shallow navigate or its Back asked the server");
  assert.equal(await page.textContent("#server-view"), "v1");
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `URL ${url.pathname + url.search}, history +${afterPush - before}, requests ${requests.length}`;
});

check("two functional search updates in one handler compose into one entry", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/search?view=v1`);
  await ready(page, "#batch-panel");
  const before = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click("#batch-panel");
  await page.waitForFunction(() => document.querySelector("#client-panel")?.textContent === "xx");
  await absenceWindow(page);
  const url = new URL(page.url());
  const after = await page.evaluate(() => history.length);
  const requests = net.since(mark).filter((r) => r.rsc || r.document);
  assert.equal(url.search, "?panel=xx&view=v1");
  assert.equal(after - before, 1, "two pushes in one handler did not make one entry");
  assert.deepEqual(requests, [], "a search update asked the server");
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `URL ${url.search}, history +${after - before}`;
});

async function searchUpdateRun(page, net, origin, button) {
  await page.goto(`${origin}/demo/router/e2e/search?view=v1`);
  await ready(page, button);
  const before = await page.evaluate(() => history.length);
  const mark = net.mark();
  await page.click(button);
  await page.waitForFunction(() => document.querySelector("#search-result")?.textContent !== "");
  await absenceWindow(page);
  const url = new URL(page.url());
  const shown = await page.evaluate(() => ({
    result: document.querySelector("#search-result").textContent,
    view: document.querySelector("#server-view").textContent,
    serverPanel: document.querySelector("#server-panel").textContent,
    clientPanel: document.querySelector("#client-panel").textContent,
  }));
  return {
    search: url.search,
    shown,
    entries: (await page.evaluate(() => history.length)) - before,
    requests: net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document),
  };
}

check("a search update that changes a key without ~shallow asks the server", async ({ page, net, origin }) => {
  const run = await searchUpdateRun(page, net, origin, "#update-view");
  assert.equal(run.search, "?view=v2");
  assert.deepEqual(run.shown, {
    result: "committed /demo/router/e2e/search?view=v2",
    view: "v2",
    serverPanel: "none",
    clientPanel: "none",
  });
  assert.equal(run.entries, 1, "a Push search update did not add one entry");
  assert.deepEqual(
    run.requests.map((r) => r.url),
    ["/demo/router/e2e/search?view=v2"],
    "the search update did not ask the server once",
  );
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `URL ${run.search}, history +${run.entries}, requests ${run.requests.length}`;
});

check("a Replace search update that asks the server keeps the history entry", async ({ page, net, origin }) => {
  const run = await searchUpdateRun(page, net, origin, "#replace-view");
  assert.equal(run.search, "?view=v4");
  assert.equal(run.shown.view, "v4");
  assert.equal(run.entries, 0, "a Replace search update added an entry");
  assert.equal(run.requests.length, 1, "the search update did not ask the server once");
  return `URL ${run.search}, history +${run.entries}`;
});

for (const [button, order] of [
  ["#batch-mixed", "shallow first"],
  ["#batch-mixed-reverse", "server first"],
]) {
  check(`two search updates in one handler, ${order}, ask the server for both and push one entry`, async ({ page, net, origin }) => {
    const run = await searchUpdateRun(page, net, origin, button);
    assert.equal(run.search, "?panel=x&view=v3");
    assert.deepEqual(run.shown, {
      result: "committed /demo/router/e2e/search?panel=x&view=v3",
      view: "v3",
      serverPanel: "x",
      clientPanel: "x",
    });
    assert.equal(run.entries, 1, "two Push updates in one handler did not make one entry");
    assert.equal(run.requests.at(-1)?.url, "/demo/router/e2e/search?panel=x&view=v3", "the last request was not for both updates");
    assert.ok(run.requests.every((r) => !r.document), "a search update loaded a document");
    assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
    return `URL ${run.search}, history +${run.entries}, requests ${JSON.stringify(run.requests.map((r) => r.url))}`;
  });
}

check("a blocker holds a search update that asks the server, a shallow update cancels it, proceed runs it", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/search?view=v1`);
  await ready(page, "#search-block");
  const before = await page.evaluate(() => history.length);
  const blockerText = () => page.textContent("#search-blocker");
  await page.click("#search-block");
  const mark = net.mark();
  await page.click("#update-view");
  await page.waitForFunction(() => document.querySelector("#search-blocker").textContent.startsWith("blocked"));
  const held = await blockerText();
  const heldSearch = new URL(page.url()).search;
  await page.click("#set-panel");
  await page.waitForFunction(() => document.querySelector("#client-panel").textContent === "s");
  await absenceWindow(page);
  const afterShallow = {
    search: new URL(page.url()).search,
    blocker: await blockerText(),
    result: await page.textContent("#search-result"),
  };
  await page.click("#update-view");
  await page.waitForFunction(() => document.querySelector("#search-blocker").textContent.startsWith("blocked"));
  await page.click("#search-proceed");
  await page.waitForFunction(() => document.querySelector("#server-view")?.textContent === "v2");
  await absenceWindow(page);
  const final = {
    search: new URL(page.url()).search,
    result: await page.textContent("#search-result"),
    serverPanel: await page.textContent("#server-panel"),
  };
  const entries = (await page.evaluate(() => history.length)) - before;
  const requests = net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document);
  assert.equal(held, "blocked /demo/router/e2e/search?view=v2Leave");
  assert.equal(heldSearch, "?view=v1", "the held search update changed the URL");
  assert.deepEqual(afterShallow, {
    search: "?panel=s&view=v1",
    blocker: "unblocked",
    result: "committed /demo/router/e2e/search?panel=s&view=v1",
  });
  assert.deepEqual(final, {
    search: "?panel=s&view=v2",
    result: "committed /demo/router/e2e/search?panel=s&view=v2",
    serverPanel: "s",
  });
  assert.equal(entries, 2, "expected one entry for the shallow updates and one for the proceeded update");
  assert.deepEqual(
    requests.map((r) => r.url),
    ["/demo/router/e2e/search?panel=s&view=v2"],
    "only the proceeded update should ask the server",
  );
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `held ${JSON.stringify(held)}, after the shallow update ${JSON.stringify(afterShallow)}, after proceed ${JSON.stringify(final)}, history +${entries}`;
});

check("the sidebar search asks the server once after typing stops, and at once on Enter", async ({ page, net, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, "#sidebar-search-input");
  await page.clock.install();
  await page.clock.pauseAt(Date.now() + 1_000);
  const before = await page.evaluate(() => history.length);
  const mark = net.mark();
  const searches = () => net.since(mark).filter((r) => (r.rsc && !r.prefetch) || r.document).map((r) => r.url);
  await page.type("#sidebar-search-input", "abc");
  const typed = await page.inputValue("#sidebar-search-input");
  await page.clock.runFor(299);
  const beforeDelay = searches();
  const waiting = await page.inputValue("#sidebar-search-input");
  const debounced = page.waitForRequest((r) => r.url().endsWith("/demo/router/e2e?text=abc"));
  await page.clock.runFor(1);
  await debounced;
  const submitted = page.waitForRequest((r) => r.url().endsWith("/demo/router/e2e?text=abcd"));
  await page.type("#sidebar-search-input", "d");
  await page.press("#sidebar-search-input", "Enter");
  await submitted;
  await page.clock.resume();
  await page.waitForFunction(() => location.search === "?text=abcd");
  await absenceWindow(page);
  const after = {
    requests: searches(),
    input: await page.inputValue("#sidebar-search-input"),
    entries: (await page.evaluate(() => history.length)) - before,
  };
  assert.equal(typed, "abc", "the input did not show the typed text at once");
  assert.deepEqual(beforeDelay, [], "the search asked the server before 300 ms without typing");
  assert.equal(waiting, "abc", "the input lost the typed text while the update waited");
  assert.deepEqual(
    after,
    { requests: ["/demo/router/e2e?text=abc", "/demo/router/e2e?text=abcd"], input: "abcd", entries: 0 },
    "expected one request after typing stopped and one on Enter",
  );
  assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
  return `requests ${JSON.stringify(after.requests)}, input ${after.input}, history +${after.entries}`;
});

async function withReducedMotion(browser, run) {
  const context = await browser.newContext({ viewport: { width: 1280, height: 720 }, reducedMotion: "reduce" });
  const page = await context.newPage();
  const net = watch(page);
  try {
    return await run(page, net);
  } finally {
    await context.close();
  }
}

async function onChecksWithPatchBase(page, origin) {
  await page.goto(`${origin}/demo/router/e2e/long`);
  await ready(page, ".long-back");
  await page.click(".long-back");
  await page.waitForSelector("#e2e-page");
  await ready(page, ".link-group-slow");
}

check("a navigation during a pending page renders its own target", async ({ browser, origin }) =>
  withReducedMotion(browser, async (page, net) => {
    const kinds = responseKinds(page);
    await onChecksWithPatchBase(page, origin);
    await closeGate(page);
    await page.click(".link-group-slow");
    await renderedInTransition(page, "group-slow");
    await page.click(".link-group-fast");
    await page.waitForSelector("#e2e-group-fast", { timeout: 10_000 });
    await releaseGate(page);
    await absenceWindow(page);
    const shown = await page.evaluate(() => ({
      path: location.pathname,
      group: document.querySelector("#e2e-group") !== null,
      fast: document.querySelector("#e2e-group-fast") !== null,
      checks: document.querySelector("#e2e-page") !== null,
      slow: document.querySelector("#e2e-slow") !== null,
    }));
    assert.deepEqual(
      shown,
      { path: "/demo/router/e2e/group/fast", group: true, fast: true, checks: false, slow: false },
      "the second navigation did not show its own page",
    );
    assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
    return `responses ${JSON.stringify(kinds)}, shown ${JSON.stringify(shown)}`;
  }),
);

check("a search update on the old page during a pending page stays on the old page", async ({ browser, origin }) =>
  withReducedMotion(browser, async (page, net) => {
    await page.goto(`${origin}/demo/router/e2e`);
    await ready(page, ".link-slow");
    const before = await page.evaluate(() => history.length);
    await closeGate(page);
    await page.click(".link-slow");
    await renderedInTransition(page, "slow");
    await page.click("#pending-search");
    await releaseGate(page);
    await absenceWindow(page);
    const shown = await page.evaluate(() => ({
      url: location.pathname + location.search,
      checks: document.querySelector("#e2e-page") !== null,
      slow: document.querySelector("#e2e-slow") !== null,
      pending: document.querySelector("#slow-pending")?.textContent,
    }));
    const after = await page.evaluate(() => history.length);
    assert.deepEqual(
      shown,
      { url: "/demo/router/e2e?text=pending", checks: true, slow: false, pending: "idle" },
      "the search update did not apply to the page on screen",
    );
    assert.equal(after - before, 0, "the canceled navigation left a history entry");
    assert.deepEqual(reactConsole(net), [], "React errors or warnings in the console");
    return `shown ${JSON.stringify(shown)}, history +${after - before}`;
  }),
);

check("request headers reach prefetches and navigations, read when each starts", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e`);
  await ready(page, ".link-long");
  const sent = [];
  page.on("request", (request) => {
    const headers = request.headers();
    if (!headers["router-registry"]) return;
    sent.push({
      path: new URL(request.url()).pathname,
      kind: headers["router-prefetch"] ?? "navigation",
      request: Number(headers["e2e-request"]),
      registry: headers["router-registry"],
    });
  });
  const prefetched = prefetchOf(page, "/demo/router/e2e/long", "intent");
  await page.hover(".link-long");
  await prefetched;
  await page.click(".link-off");
  await page.waitForSelector("#e2e-off");
  assert.deepEqual(
    sent.filter((entry) => entry.path !== "/demo/router/e2e").map((entry) => [entry.path, entry.kind]),
    [
      ["/demo/router/e2e/long", "intent"],
      ["/demo/router/e2e/off", "navigation"],
    ],
  );
  assert.ok(
    sent.every((entry, index) => entry.request > (sent[index - 1]?.request ?? 0)),
    "a request reused the value of an earlier one",
  );
  assert.ok(
    sent.every((entry) => entry.registry !== "app"),
    "the application's Router-Registry replaced the router's",
  );
  return `sent ${JSON.stringify(sent)}`;
});

check("a search update that asks the server sends the request headers", async ({ page, origin }) => {
  await page.goto(`${origin}/demo/router/e2e/search?view=v1`);
  await ready(page, "#update-view");
  const asked = page.waitForRequest((request) => new URL(request.url()).search === "?view=v2");
  await page.click("#update-view");
  const headers = (await asked).headers();
  assert.ok(Number(headers["e2e-request"]) > 0, "the search update sent no request headers");
  assert.notEqual(headers["router-registry"], "app", "the application's Router-Registry replaced the router's");
  return `E2e-Request ${headers["e2e-request"]}`;
});

check("a requestHeaders that raises or a header the browser rejects fails the request", async ({ page, origin }) => {
  const outcomes = {};
  for (const [name, requestHeaders] of [
    ["raises", "() => { throw new Error('no headers'); }"],
    ["invalid name", "() => [['bad name', 'x']]"],
  ]) {
    await page.goto(`${origin}/demo/router/e2e`);
    await ready(page, ".link-off");
    const pageErrors = [];
    const onError = (error) => pageErrors.push(String(error));
    page.on("pageerror", onError);
    await page.evaluate((source) => {
      window.e2eRequestHeaders = (0, eval)(source);
      window.__routerNavigationErrors = [];
    }, requestHeaders);
    let prefetches = 0;
    const onRequest = (request) => request.headers()["router-prefetch"] && prefetches++;
    page.on("request", onRequest);
    await page.hover(".link-long");
    await page.click(".link-off");
    await page.waitForFunction(() => window.__routerNavigationErrors.length > 0);
    const after = await page.evaluate(() => ({
      path: location.pathname,
      errors: window.__routerNavigationErrors,
      pending: document.querySelectorAll("a.link-pending").length,
    }));
    page.off("request", onRequest);
    page.off("pageerror", onError);
    assert.deepEqual(
      after,
      {
        path: "/demo/router/e2e",
        errors: [{ target: "/demo/router/e2e/off", message: "navigation request failed", recovery: "stay-on-page" }],
        pending: 0,
      },
      `${name}: the navigation did not fail on the page`,
    );
    assert.equal(prefetches, 0, `${name}: a prefetch request was sent`);
    assert.deepEqual(pageErrors, [], `${name}: an exception escaped`);
    outcomes[name] = after.errors[0].message;
  }
  return JSON.stringify(outcomes);
});

const server = await startServer();
const browser = await chromium.launch({ executablePath: await chromiumPath() });
let failures = 0;
let ran = 0;
try {
  for (const { name, run } of checks) {
    if (only && !name.includes(only)) continue;
    ran++;
    const context = await browser.newContext({ viewport: { width: 1280, height: 720 } });
    const page = await context.newPage();
    const net = watch(page);
    try {
      const detail = await run({ page, net, origin: server.origin, browser });
      console.log(`PASS ${name}: ${detail}`);
    } catch (error) {
      failures++;
      console.log(`FAIL ${name}: ${error.message.split("\n")[0]}`);
      if (error.actual !== undefined || error.expected !== undefined) {
        console.log(`  actual ${JSON.stringify(error.actual)} expected ${JSON.stringify(error.expected)}`);
      }
      if (net.console.length) console.log(`  console: ${JSON.stringify(net.console)}`);
      if (net.failed.length) console.log(`  failed responses: ${JSON.stringify(net.failed)}`);
    }
    await context.close();
  }
} finally {
  await browser.close();
  server.stop();
}
console.log(`${ran - failures}/${ran} checks passed`);
process.exit(failures === 0 ? 0 : 1);
