(function () {
  var themeStorageKey = "easyhack-theme";
  var root = document.documentElement;

  function normalizeThemeMode(mode) {
    if (mode === "dark" || mode === "light") {
      return mode;
    }
    return "auto";
  }

  function getSystemTheme() {
    if (!window.matchMedia) {
      return "light";
    }

    return window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light";
  }

  function resolveTheme(mode) {
    var normalizedMode = normalizeThemeMode(mode);
    if (normalizedMode === "light" || normalizedMode === "dark") {
      return normalizedMode;
    }
    return getSystemTheme();
  }

  function getStoredThemeMode() {
    try {
      return normalizeThemeMode(window.localStorage.getItem(themeStorageKey));
    } catch (err) {
      return "auto";
    }
  }

  function getNextThemeMode(mode) {
    var normalizedMode = normalizeThemeMode(mode);
    if (normalizedMode === "auto") {
      return "dark";
    }
    if (normalizedMode === "dark") {
      return "light";
    }
    return "auto";
  }

  function syncMarkdownTheme(theme) {
    var link = document.querySelector("[data-markdown-theme-link]");
    var isDark = theme === "dark";
    var nextHref;

    if (!link) {
      return;
    }

    nextHref = isDark
      ? link.getAttribute("data-dark-href")
      : link.getAttribute("data-light-href");

    if (nextHref) {
      link.setAttribute("href", nextHref);
    }
  }

  function updateToggleLabel(mode) {
    var toggleButton = document.querySelector("[data-theme-toggle]");
    var toggleText = toggleButton
      ? toggleButton.querySelector("[data-theme-toggle-text]")
      : null;
    var lightLabel;
    var darkLabel;
    var autoLabel;
    var normalizedMode = normalizeThemeMode(mode);

    if (!toggleButton || !toggleText) {
      return;
    }

    lightLabel = toggleButton.getAttribute("data-theme-light-label") || "Light";
    darkLabel = toggleButton.getAttribute("data-theme-dark-label") || "Dark";
    autoLabel = toggleButton.getAttribute("data-theme-auto-label") || "Auto";

    if (normalizedMode === "dark") {
      toggleText.textContent = darkLabel;
    } else if (normalizedMode === "light") {
      toggleText.textContent = lightLabel;
    } else {
      toggleText.textContent = autoLabel;
    }

    toggleButton.setAttribute("data-theme-mode", normalizedMode);
    toggleButton.setAttribute(
      "aria-pressed",
      normalizedMode === "auto" ? "false" : "true"
    );
  }

  function applyThemeMode(mode, persist) {
    var normalizedMode = normalizeThemeMode(mode);
    var resolvedTheme = resolveTheme(normalizedMode);

    root.setAttribute("data-theme-mode", normalizedMode);
    root.setAttribute("data-resolved-theme", resolvedTheme);
    syncMarkdownTheme(resolvedTheme);

    if (persist) {
      try {
        if (normalizedMode === "dark" || normalizedMode === "light") {
          window.localStorage.setItem(themeStorageKey, normalizedMode);
        } else {
          window.localStorage.removeItem(themeStorageKey);
        }
      } catch (err) {
        if (window.console && typeof window.console.warn === "function") {
          window.console.warn("Unable to persist theme preference", err);
        }
      }
    }

    updateToggleLabel(normalizedMode);
  }

  function initToggle() {
    var toggleButton = document.querySelector("[data-theme-toggle]");
    var currentMode = normalizeThemeMode(
      root.getAttribute("data-theme-mode") || getStoredThemeMode()
    );

    syncMarkdownTheme(resolveTheme(currentMode));

    if (!toggleButton || toggleButton.getAttribute("data-theme-bound") === "true") {
      updateToggleLabel(currentMode);
      return;
    }

    toggleButton.setAttribute("data-theme-bound", "true");
    updateToggleLabel(currentMode);
    toggleButton.addEventListener("click", function () {
      var nextCurrentMode = normalizeThemeMode(
        root.getAttribute("data-theme-mode") || getStoredThemeMode()
      );
      var nextMode = getNextThemeMode(nextCurrentMode);
      applyThemeMode(nextMode, true);
    });
  }

  applyThemeMode(getStoredThemeMode(), false);

  if (window.matchMedia) {
    var media = window.matchMedia("(prefers-color-scheme: dark)");
    var handleThemeChange = function () {
      if (normalizeThemeMode(root.getAttribute("data-theme-mode")) === "auto") {
        applyThemeMode("auto", false);
      }
    };

    if (typeof media.addEventListener === "function") {
      media.addEventListener("change", handleThemeChange);
    } else if (typeof media.addListener === "function") {
      media.addListener(handleThemeChange);
    }
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initToggle, { once: true });
  } else {
    initToggle();
  }
})();