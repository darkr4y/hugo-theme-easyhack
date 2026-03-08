(function () {
  var storageKey = "easyhack-theme";
  var root = document.documentElement;
  var toggleButton = document.querySelector("[data-theme-toggle]");
  var toggleText = toggleButton
    ? toggleButton.querySelector("[data-theme-toggle-text]")
    : null;

  function getSystemTheme() {
    if (!window.matchMedia) {
      return "light";
    }
    return window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light";
  }

  function updateToggleLabel(mode) {
    if (!toggleButton || !toggleText) {
      return;
    }

    var lightLabel =
      toggleButton.getAttribute("data-theme-light-label") || "Light";
    var darkLabel = toggleButton.getAttribute("data-theme-dark-label") || "Dark";

    if (mode === "dark") {
      toggleText.textContent = darkLabel;
      return;
    }

    if (mode === "light") {
      toggleText.textContent = lightLabel;
      return;
    }

    toggleText.textContent = getSystemTheme() === "dark" ? darkLabel : lightLabel;
  }

  function applyTheme(theme, persist) {
    if (theme === "dark" || theme === "light") {
      root.setAttribute("data-theme", theme);
    } else {
      root.removeAttribute("data-theme");
    }

    if (persist) {
      try {
        if (theme === "dark" || theme === "light") {
          window.localStorage.setItem(storageKey, theme);
        } else {
          window.localStorage.removeItem(storageKey);
        }
      } catch (err) {
        if (window.console && typeof window.console.warn === "function") {
          window.console.warn("Unable to persist theme preference", err);
        }
      }
    }

    updateToggleLabel(theme || "auto");
  }

  var savedTheme = null;
  try {
    savedTheme = window.localStorage.getItem(storageKey);
  } catch (err) {
    savedTheme = null;
  }

  if (savedTheme === "dark" || savedTheme === "light") {
    applyTheme(savedTheme, false);
  } else {
    updateToggleLabel("auto");
  }

  if (toggleButton) {
    toggleButton.addEventListener("click", function () {
      var currentTheme = root.getAttribute("data-theme");
      if (currentTheme !== "dark" && currentTheme !== "light") {
        currentTheme = getSystemTheme();
      }

      var nextTheme = currentTheme === "dark" ? "light" : "dark";
      applyTheme(nextTheme, true);
    });
  }

  if (window.matchMedia) {
    var media = window.matchMedia("(prefers-color-scheme: dark)");
    if (typeof media.addEventListener === "function") {
      media.addEventListener("change", function () {
        if (!root.getAttribute("data-theme")) {
          updateToggleLabel("auto");
        }
      });
    }
  }

  if (window.console && typeof window.console.info === "function") {
    window.console.info("EasyHack theme assets loaded");
  }
})();
