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

  function initDailyQuote() {
    var quoteElement = document.querySelector("[data-daily-quote]");
    if (!quoteElement) {
      return;
    }

    var locale = (document.documentElement.lang || "zh-cn").toLowerCase();
    var isZh = locale.indexOf("zh") === 0;
    var quoteApi =
      quoteElement.getAttribute("data-quote-api") ||
      "https://v1.hitokoto.cn/?encode=json";
    var dateLabel = quoteElement.getAttribute("data-date-label") || "今天是";
    var separator = quoteElement.getAttribute("data-separator") || "：";
    var loadingText =
      quoteElement.getAttribute("data-loading-text") || "正在获取今日名言...";
    var fallbackText =
      quoteElement.getAttribute("data-fallback-text") || "保持热爱，持续学习。";

    function todayText() {
      var now = new Date();
      var year = now.getFullYear();
      var month = String(now.getMonth() + 1).padStart(2, "0");
      var day = String(now.getDate()).padStart(2, "0");
      if (isZh) {
        return year + "年" + month + "月" + day + "日";
      }
      return year + "-" + month + "-" + day;
    }

    function prefixText() {
      var dateText = todayText();
      if (isZh) {
        return dateLabel + dateText + separator;
      }
      return dateLabel + " " + dateText + separator + " ";
    }

    var prefix = prefixText();
    quoteElement.textContent = isZh
      ? loadingText + " " + prefix
      : prefix + loadingText;

    fetch(quoteApi, {
      method: "GET",
      headers: { Accept: "application/json" },
    })
      .then(function (response) {
        if (!response.ok) {
          throw new Error("quote api error: " + response.status);
        }
        return response.json();
      })
      .then(function (payload) {
        var quote =
          (payload && (payload.hitokoto || payload.quote || payload.text)) || "";
        quote = String(quote).trim();
        if (!quote) {
          throw new Error("quote payload is empty");
        }

        var from =
          (payload && (payload.from_who || payload.from || payload.source)) || "";
        from = String(from).trim();
        var sourceSuffix = from ? " —— " + from : "";
        quoteElement.textContent = prefix + quote + sourceSuffix;
      })
      .catch(function () {
        quoteElement.textContent = prefix + fallbackText;
      });
  }

  initDailyQuote();

  if (window.console && typeof window.console.info === "function") {
    window.console.info("EasyHack theme assets loaded");
  }
})();
