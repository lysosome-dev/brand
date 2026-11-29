// Mac app screenshots for ads and the website, dark theme, @2x PNG.
//   node app-shots/capture.mjs <url-of-the-app-ui>
// The URL is the desktop app's own UI (its React front end) served outside the Tauri
// shell, e.g. `vite preview` of a build. Outside Tauri the app runs on its built-in
// example data: synthetic and deterministic, with no real paths (home is /Users/me).
// Window sizes are the app's own (main 1280x840, menu bar popover 380x580), plus
// one narrow 960x700 main window for the compact caches shot.
import { chromium } from "playwright";
import path from "node:path";
import { fileURLToPath } from "node:url";

const url = process.argv[2];
if (!url) { console.error("usage: node app-shots/capture.mjs <app-ui-url>"); process.exit(2); }
const here = path.dirname(fileURLToPath(import.meta.url));
const MAC_UA = "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0 Safari/537.36";

const browser = await chromium.launch();
async function open(hash, width, height) {
  const ctx = await browser.newContext({
    viewport: { width, height }, deviceScaleFactor: 2, colorScheme: "dark",
    reducedMotion: "reduce", userAgent: MAC_UA,
  });
  const p = await ctx.newPage();
  await p.goto(url + hash, { waitUntil: "networkidle" });
  await p.evaluate(() => document.fonts.ready);
  await p.waitForTimeout(1200); // let the demo scan finish and the gauge settle
  return p;
}
async function shot(p, name) {
  await p.screenshot({ path: path.join(here, `${name}.png`) });
  console.log(`wrote app-shots/${name}.png`);
}

// Menu bar popover: disk gauge and the reclaimable total.
const pop = await open("#popover", 380, 580);
await shot(pop, "popover-dark");

// Main window: each section, reached with the app's own ⌘-number shortcuts.
const main = await open("", 1280, 840);
await shot(main, "overview-dark");
for (const [key, name] of [["2", "worktrees-dark"], ["4", "models-dark"], ["5", "caches-dark"]]) {
  await main.keyboard.press(`Meta+${key}`);
  await main.waitForTimeout(600);
  await shot(main, name);
}

// Ad variants. AI models only, largest first: Ollama, Hugging Face and LM Studio, no
// simulator runtimes or container images.
await main.keyboard.press("Meta+4");
await main.waitForTimeout(300);
await main.getByRole("button", { name: "AI models", exact: true }).click();
await main.getByRole("button", { name: "Largest", exact: true }).click();
await main.waitForTimeout(400);
await shot(main, "models-ai-dark");

// Compact Caches & tools for small ad formats: a narrow window, so name, idle, size and
// safety pill sit close together instead of spread across a 1280 px table. Only the
// capture's theme changes: secondary text (commands, paths, "idle", counts) is a little
// brighter so it survives being scaled down to a phone-width ad.
const compact = await open("", 960, 700);
await compact.keyboard.press("Meta+5");
await compact.waitForTimeout(600);
await compact.addStyleTag({ content: ":root { --muted: #c3b9d6; --faint: #968bab; }" });
await compact.waitForTimeout(100);
await shot(compact, "caches-compact-dark");

// A calm overview: `?calm` is example data whose disk isn't about to fill, so there is
// no forecast banner and "safe to reclaim" is the one number on screen.
const calm = await open("?calm", 1280, 840);
await shot(calm, "overview-calm-dark");
await browser.close();
