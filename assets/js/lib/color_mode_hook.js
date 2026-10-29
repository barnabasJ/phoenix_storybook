import "./color_mode";

const colorMode = () => window.PhoenixStorybookColorMode;

export const ColorModeHook = {
  mounted() {
    this.onSetColorMode = (event) => {
      colorMode().select(event.detail?.mode);
      this.syncColorMode();
    };
    this.onStorageColorMode = (event) => {
      if (event.key === colorMode().storageKey || event.key === null) {
        colorMode().restore(event.newValue);
        this.syncColorMode();
      }
    };
    this.onSystemColorMode = () => this.syncColorMode();
    window.addEventListener("psb:set-color-mode", this.onSetColorMode);
    window.addEventListener("storage", this.onStorageColorMode);
    colorMode().media?.addEventListener?.("change", this.onSystemColorMode);
    colorMode().apply();
  },

  destroyed() {
    window.removeEventListener("psb:set-color-mode", this.onSetColorMode);
    window.removeEventListener("storage", this.onStorageColorMode);
    colorMode().media?.removeEventListener?.("change", this.onSystemColorMode);
  },

  selectedColorMode() {
    return colorMode().selectedColorMode();
  },

  actualColorMode(selectedMode) {
    return colorMode().actualColorMode(selectedMode);
  },

  toggleColorModeClass(mode) {
    colorMode().apply(mode);
  },

  syncColorMode() {
    const selectedMode = this.selectedColorMode();
    const actualMode = this.actualColorMode(selectedMode);
    this.toggleColorModeClass(actualMode);
    this.pushEvent("psb:set-color-mode", {
      selected_mode: selectedMode,
      mode: actualMode,
    });
  },
};
