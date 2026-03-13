(function () {
  var quoteStoragePrefix = "easyhack-daily-quote::";
  var root = document.documentElement;
  var quoteRequestTimeout = 4000;

  function initDailyQuote() {
    var quoteElement = document.querySelector("[data-daily-quote]");
    if (!quoteElement) {
      return;
    }

    var locale = (
      root.getAttribute("data-lang") ||
      document.documentElement.lang ||
      "zh-cn"
    ).toLowerCase();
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

    if (typeof window.fetch !== "function") {
      quoteElement.textContent = prefixText() + fallbackText;
      return;
    }

    function todayDateKey() {
      var now = new Date();
      var year = now.getFullYear();
      var month = String(now.getMonth() + 1).padStart(2, "0");
      var day = String(now.getDate()).padStart(2, "0");
      return year + "-" + month + "-" + day;
    }

    function todayText() {
      var dateKey = todayDateKey();
      if (isZh) {
        return dateKey.replace(/-/g, "年").replace(/年(\d{2})$/, "月$1日");
      }
      return dateKey;
    }

    function prefixText() {
      var dateText = todayText();
      if (isZh) {
        return dateLabel + dateText + separator;
      }
      return dateLabel + " " + dateText + separator + " ";
    }

    function getQuoteCacheKey() {
      return (
        quoteStoragePrefix +
        todayDateKey() +
        "::" +
        encodeURIComponent(quoteApi)
      );
    }

    function readCachedQuote() {
      try {
        var raw = window.localStorage.getItem(getQuoteCacheKey());
        if (!raw) {
          return null;
        }

        var payload = JSON.parse(raw);
        if (!payload || typeof payload.quote !== "string") {
          return null;
        }

        var cachedQuote = payload.quote.trim();
        if (!cachedQuote) {
          return null;
        }

        return {
          quote: cachedQuote,
          from: String(payload.from || "").trim(),
        };
      } catch (err) {
        return null;
      }
    }

    function writeCachedQuote(quote, from) {
      try {
        window.localStorage.setItem(
          getQuoteCacheKey(),
          JSON.stringify({
            quote: quote,
            from: from,
            date: todayDateKey(),
          })
        );
      } catch (err) {
        if (window.console && typeof window.console.warn === "function") {
          window.console.warn("Unable to cache daily quote", err);
        }
      }
    }

    function cleanupQuoteCache() {
      try {
        var activeKey = getQuoteCacheKey();
        var staleKeys = [];
        var i = 0;

        for (i = 0; i < window.localStorage.length; i += 1) {
          var key = window.localStorage.key(i);
          if (key && key.indexOf(quoteStoragePrefix) === 0 && key !== activeKey) {
            staleKeys.push(key);
          }
        }

        for (i = 0; i < staleKeys.length; i += 1) {
          window.localStorage.removeItem(staleKeys[i]);
        }
      } catch (err) {
        return;
      }
    }

    function renderQuote(quote, from) {
      var sourceSuffix = from ? " —— " + from : "";
      quoteElement.textContent = prefix + quote + sourceSuffix;
    }

    var prefix = prefixText();
    var cachedQuote = readCachedQuote();
    if (cachedQuote) {
      renderQuote(cachedQuote.quote, cachedQuote.from);
      return;
    }

    quoteElement.textContent = prefix + loadingText;

    var controller = typeof window.AbortController === "function"
      ? new window.AbortController()
      : null;
    var timeoutId = controller
      ? window.setTimeout(function () {
          controller.abort();
        }, quoteRequestTimeout)
      : null;

    fetch(quoteApi, {
      method: "GET",
      headers: { Accept: "application/json" },
      signal: controller ? controller.signal : undefined,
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

        renderQuote(quote, from);
        writeCachedQuote(quote, from);
        cleanupQuoteCache();
      })
      .catch(function () {
        quoteElement.textContent = prefix + fallbackText;
      })
      .finally(function () {
        if (timeoutId !== null) {
          window.clearTimeout(timeoutId);
        }
      });
  }

  initDailyQuote();
})();
