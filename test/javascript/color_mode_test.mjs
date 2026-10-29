import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { test } from "node:test";
import { runInNewContext } from "node:vm";

const source = readFileSync(new URL("../../assets/js/lib/color_mode.js", import.meta.url), "utf8");

function documentFor({ stored = null, dark = false, denied = false, enabled = true, frame = false, url = "http://localhost/" } = {}) {
  const tokens = new Set(["psb", "host-class"]);
  const root = {
    dataset: {
      psbColorMode: String(enabled),
      psbColorModeDarkClass: "theme-dark dark-extra",
      psbColorModeLightClass: "theme-light light-extra",
      psbColorModeFrame: String(frame),
    },
    classList: {
      contains: (value) => tokens.has(value),
      add: (...values) => values.forEach((value) => tokens.add(value)),
      remove: (...values) => values.forEach((value) => tokens.delete(value)),
      toggle: (value, on) => on ? tokens.add(value) : tokens.delete(value),
    },
  };
  const media = { matches: dark };
  const writes = [];
  const window = {
    location: { href: url },
    matchMedia: () => media,
    localStorage: {
      getItem() { if (denied) throw new Error("storage denied"); return stored; },
      setItem(key, value) { if (denied) throw new Error("storage denied"); writes.push([key, value]); },
    },
  };
  const context = { window, document: { documentElement: root }, URL };
  runInNewContext(source, context);
  return { mode: window.PhoenixStorybookColorMode, root, tokens, media, writes, context };
}

function assertPalette(doc, mode) {
  assert.equal(doc.root.dataset.psbActualColorMode, mode);
  assert.equal(doc.tokens.has("theme-dark"), mode === "dark");
  assert.equal(doc.tokens.has("dark-extra"), mode === "dark");
  assert.equal(doc.tokens.has("theme-light"), mode === "light");
  assert.equal(doc.tokens.has("light-extra"), mode === "light");
  assert.equal(doc.tokens.has("psb:dark"), mode === "dark");
  assert.ok(doc.tokens.has("psb"));
  assert.ok(doc.tokens.has("host-class"));
}

test("stored modes apply synchronously and mode changes update both root palettes", () => {
  for (const selected of ["light", "dark"]) {
    const doc = documentFor({ stored: selected, dark: selected === "light" });
    assertPalette(doc, selected);
    doc.mode.select(selected === "light" ? "dark" : "light");
    assertPalette(doc, selected === "light" ? "dark" : "light");
    assert.equal(doc.writes[0][0], "psb_selected_color_mode");
    assert.equal(doc.writes[0][1], selected === "light" ? "dark" : "light");
  }
});

test("system and invalid preferences track actual media without replacing host classes", () => {
  for (const stored of [null, "system", "invalid"]) {
    const doc = documentFor({ stored, dark: true });
    assert.equal(doc.mode.selectedColorMode(), "system");
    assertPalette(doc, "dark");
    doc.media.matches = false;
    doc.mode.apply();
    assertPalette(doc, "light");
    doc.mode.restore("dark");
    assertPalette(doc, "dark");
  }
});

test("denied storage retains a usable in-memory choice and repeated bootstrap is idempotent", () => {
  const doc = documentFor({ denied: true, dark: true });
  assertPalette(doc, "dark");
  doc.mode.select("light");
  assertPalette(doc, "light");
  runInNewContext(source, doc.context);
  assert.equal(doc.context.window.PhoenixStorybookColorMode, doc.mode);
  assert.equal(doc.mode.selectedColorMode(), "light");
  assertPalette(doc, "light");
});

test("disabled support leaves classes and actual palette marker untouched", () => {
  const doc = documentFor({ enabled: false, stored: "dark" });
  doc.mode.select("light");
  assert.deepEqual([...doc.tokens], ["psb", "host-class"]);
  assert.equal(doc.root.dataset.psbActualColorMode, undefined);
});

test("explicit iframe mode precedes storage and system, invalid iframe mode falls back", () => {
  const doc = documentFor({ frame: true, stored: "dark", dark: true, url: "http://localhost/frame?color_mode=light" });
  assertPalette(doc, "light");
  doc.mode.select("dark");
  assertPalette(doc, "light");
  assertPalette(documentFor({ frame: true, stored: "dark", url: "http://localhost/frame?color_mode=invalid" }), "dark");
});


const storageSource = readFileSync(new URL("../../assets/js/lib/browser_storage.js", import.meta.url), "utf8");
const { browserStorage } = await import(`data:text/javascript;base64,${Buffer.from(storageSource).toString("base64")}`);

test("LiveSocket storage adapters use the actual store when it is available", () => {
  const data = new Map([["persisted", "value"]]);
  const actual = {
    getItem: (key) => data.get(key) ?? null,
    setItem: (key, value) => data.set(key, value),
    removeItem: (key) => data.delete(key),
  };
  const store = browserStorage("localStorage", { localStorage: actual });
  assert.equal(store.getItem("persisted"), "value");
  store.setItem("history", 7);
  assert.equal(data.get("history"), "7");
  store.removeItem("history");
  assert.equal(data.has("history"), false);
  assert.equal(store.getItem("history"), null);
});

test("denied local/session getters retain string/null get, set and remove semantics", () => {
  for (const kind of ["localStorage", "sessionStorage"]) {
    const browser = Object.defineProperty({}, kind, { get() { throw new Error("denied"); } });
    const store = browserStorage(kind, browser);
    assert.equal(store.getItem("position"), null);
    store.setItem("position", 3);
    assert.equal(store.getItem("position"), "3");
    store.removeItem("position");
    assert.equal(store.getItem("position"), null);
    assert.equal(browserStorage(kind, browser).getItem("position"), null);
  }
});

test("a denied method switches to coherent document-local values", () => {
  const data = new Map([["read-before-denial", "retained"]]);
  let denied = false;
  const actual = {
    getItem(key) { if (denied) throw new Error("denied"); return data.get(key) ?? null; },
    setItem(key, value) { if (denied) throw new Error("denied"); data.set(key, value); },
    removeItem(key) { if (denied) throw new Error("denied"); data.delete(key); },
  };
  const store = browserStorage("sessionStorage", { sessionStorage: actual });
  assert.equal(store.getItem("read-before-denial"), "retained");
  denied = true;
  store.setItem("position", 9);
  assert.equal(store.getItem("position"), "9");
  assert.equal(store.getItem("read-before-denial"), "retained");
  store.removeItem("read-before-denial");
  assert.equal(store.getItem("read-before-denial"), null);
  assert.equal(data.has("position"), false);

  const getDenied = browserStorage("localStorage", { localStorage: actual });
  assert.equal(getDenied.getItem("other"), null);
  getDenied.setItem("other", "memory");
  assert.equal(getDenied.getItem("other"), "memory");

  const removeDenied = browserStorage("localStorage", {
    localStorage: { ...actual, getItem: () => "old" },
  });
  assert.equal(removeDenied.getItem("key"), "old");
  removeDenied.removeItem("key");
  assert.equal(removeDenied.getItem("key"), null);
});
