// LiveSocket accepts storage adapters; denied browser storage stays document-local.
export const browserStorage = (kind, browser = window) => {
  const memory = new Map();
  let storage;
  try {
    storage = browser[kind];
  } catch (_storageDenied) {
    storage = null;
  }

  return {
    getItem(key) {
      key = String(key);
      if (storage) {
        try {
          const value = storage.getItem(key);
          if (value === null) memory.delete(key);
          else memory.set(key, String(value));
          return value;
        } catch (_storageDenied) {
          storage = null;
        }
      }
      return memory.has(key) ? memory.get(key) : null;
    },
    setItem(key, value) {
      key = String(key);
      value = String(value);
      memory.set(key, value);
      if (storage) {
        try {
          storage.setItem(key, value);
        } catch (_storageDenied) {
          storage = null;
        }
      }
    },
    removeItem(key) {
      key = String(key);
      memory.delete(key);
      if (storage) {
        try {
          storage.removeItem(key);
        } catch (_storageDenied) {
          storage = null;
        }
      }
    },
  };
};
