// One per-document resolver serves the blocking head script and the live hook.
(() => {
  if (window.PhoenixStorybookColorMode) return;

  const root = document.documentElement;
  const storageKey = "psb_selected_color_mode";
  const normalize = (mode) => (["light", "dark", "system"].includes(mode) ? mode : "system");
  const enabled = root.dataset.psbColorMode === "true";
  const classes = (value) => (value || "").split(/\s+/).filter(Boolean);
  const darkClasses = classes(root.dataset.psbColorModeDarkClass);
  const lightClasses = classes(root.dataset.psbColorModeLightClass);
  const keepChromeClass = root.classList.contains("psb");
  let media;
  let selectedMode = "system";

  try {
    selectedMode = normalize(window.localStorage.getItem(storageKey));
  } catch (_storageDenied) {
    // A denied store does not prevent an in-memory selection or connection.
  }

  try {
    media = window.matchMedia("(prefers-color-scheme: dark)");
  } catch (_mediaUnavailable) {
    media = null;
  }

  const frameMode =
    root.dataset.psbColorModeFrame === "true"
      ? new URL(window.location.href).searchParams.get("color_mode")
      : null;
  const pinnedFrameMode = ["light", "dark"].includes(frameMode) ? frameMode : null;
  const actualColorMode = (selection = selectedMode) => {
    if (pinnedFrameMode) return pinnedFrameMode;
    return selection === "dark" || (normalize(selection) === "system" && media?.matches)
      ? "dark"
      : "light";
  };
  const apply = (mode = actualColorMode()) => {
    if (!enabled) return;
    root.classList.remove(...darkClasses, ...lightClasses);
    root.classList.add(...(mode === "dark" ? darkClasses : lightClasses));
    root.classList.toggle("psb:dark", mode === "dark");
    if (keepChromeClass) root.classList.add("psb");
    root.dataset.psbActualColorMode = mode;
  };
  const restore = (selection) => {
    selectedMode = normalize(selection);
    apply();
  };
  const select = (selection) => {
    restore(selection);
    try {
      window.localStorage.setItem(storageKey, selectedMode);
    } catch (_storageDenied) {
      // Keep this document's choice when browser persistence is unavailable.
    }
  };

  window.PhoenixStorybookColorMode = {
    storageKey,
    media,
    selectedColorMode: () => selectedMode,
    actualColorMode,
    apply,
    select,
    restore,
  };
  apply();
})();
