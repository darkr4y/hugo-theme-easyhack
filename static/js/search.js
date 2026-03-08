(function () {
  'use strict';

  var defaults = {
    provider: 'local',
    hitsPerPage: 8,
    indexURL: '/index.json',
    loadingText: 'Searching ...',
    noResultsText: 'No results found',
    configErrorText: 'Search is not configured yet.',
    algolia: {
      appId: '',
      searchApiKey: '',
      indexName: ''
    }
  };

  var rawConfig = window.EASYHACK_SEARCH_CONFIG || {};
  var config = {
    provider: (rawConfig.provider || defaults.provider).toLowerCase(),
    hitsPerPage: Number(rawConfig.hitsPerPage || defaults.hitsPerPage),
    indexURL: rawConfig.indexURL || defaults.indexURL,
    loadingText: rawConfig.loadingText || defaults.loadingText,
    noResultsText: rawConfig.noResultsText || defaults.noResultsText,
    configErrorText: rawConfig.configErrorText || defaults.configErrorText,
    algolia: {
      appId: (rawConfig.algolia && rawConfig.algolia.appId) || defaults.algolia.appId,
      searchApiKey: (rawConfig.algolia && rawConfig.algolia.searchApiKey) || defaults.algolia.searchApiKey,
      indexName: (rawConfig.algolia && rawConfig.algolia.indexName) || defaults.algolia.indexName
    }
  };

  var input = document.getElementById('searchInput');
  var list = document.getElementById('searchResults');
  var noResults = document.getElementById('noSearchResults');

  if (!input || !list || !noResults) {
    return;
  }

  var timerFlag;
  var lastTerm = '';
  var localIndexPromise;

  function escapeHtml(value) {
    return String(value)
      .replace(/&/g, '&amp;')
      .replace(/</g, '&lt;')
      .replace(/>/g, '&gt;')
      .replace(/"/g, '&quot;')
      .replace(/'/g, '&#39;');
  }

  function escapeRegExp(value) {
    return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  }

  function keywordsFromTerm(term) {
    return term.trim().toLowerCase().split(/[\s\-]+/).filter(Boolean);
  }

  function buildSnippet(content, term) {
    var plain = String(content || '').replace(/<[^>]+>/g, ' ').replace(/\s+/g, ' ').trim();
    if (!plain) {
      return '';
    }

    var lower = plain.toLowerCase();
    var keys = keywordsFromTerm(term);
    var first = -1;

    for (var i = 0; i < keys.length; i += 1) {
      var idx = lower.indexOf(keys[i]);
      if (idx >= 0 && (first === -1 || idx < first)) {
        first = idx;
      }
    }

    if (first === -1) {
      first = 0;
    }

    var start = Math.max(0, first - 24);
    var end = Math.min(plain.length, start + 140);
    return plain.slice(start, end);
  }

  function highlight(text, term) {
    var output = escapeHtml(text || '');
    var keys = keywordsFromTerm(term);

    for (var i = 0; i < keys.length; i += 1) {
      var key = keys[i];
      if (!key) {
        continue;
      }
      var pattern = new RegExp('(' + escapeRegExp(key) + ')', 'gi');
      output = output.replace(pattern, '<em class="search-keyword">$1</em>');
    }

    return output;
  }

  function setNoResults(visible, text) {
    noResults.textContent = text || config.noResultsText;
    noResults.style.display = visible ? 'block' : 'none';
  }

  function renderResults(results, term) {
    if (!results || results.length === 0) {
      list.innerHTML = '';
      setNoResults(true, config.noResultsText);
      return;
    }

    var items = results.map(function (item) {
      var title = item.title || 'Untitled';
      var permalink = item.permalink || '#';
      var snippet = buildSnippet(item.content || item.description || '', term);
      var snippetHtml = snippet ? '<p class="search-result">' + highlight(snippet, term) + '...</p>' : '';

      return (
        '<li>' +
          '<a href="' + escapeHtml(permalink) + '" class="search-result-list">' + highlight(title, term) + '</a>' +
          snippetHtml +
        '</li>'
      );
    });

    list.innerHTML = items.join('');
    setNoResults(false, config.noResultsText);
  }

  function loadLocalIndex() {
    if (!localIndexPromise) {
      localIndexPromise = fetch(config.indexURL, {
        headers: { Accept: 'application/json' }
      }).then(function (response) {
        if (!response.ok) {
          throw new Error('Index request failed with status ' + response.status);
        }
        return response.json();
      });
    }

    return localIndexPromise;
  }

  function matchesLocal(item, keywords) {
    var title = String(item.title || '').toLowerCase();
    var content = String(item.content || '').replace(/<[^>]+>/g, ' ').toLowerCase();

    for (var i = 0; i < keywords.length; i += 1) {
      var key = keywords[i];
      if (title.indexOf(key) === -1 && content.indexOf(key) === -1) {
        return false;
      }
    }

    return true;
  }

  function searchLocal(term) {
    var keywords = keywordsFromTerm(term);

    return loadLocalIndex().then(function (records) {
      var results = (records || []).filter(function (item) {
        return matchesLocal(item, keywords);
      });

      return results.slice(0, config.hitsPerPage);
    });
  }

  function searchAlgolia(term) {
    if (!config.algolia.appId || !config.algolia.searchApiKey || !config.algolia.indexName) {
      throw new Error('Missing Algolia configuration.');
    }

    var algoliaLite = window['algoliasearch/lite'];
    if (!algoliaLite || typeof algoliaLite.liteClient !== 'function') {
      throw new Error('Algolia SDK is not loaded.');
    }

    var client = algoliaLite.liteClient(config.algolia.appId, config.algolia.searchApiKey);
    return client.searchSingleIndex({
      indexName: config.algolia.indexName,
      searchParams: {
        query: term,
        hitsPerPage: config.hitsPerPage,
        attributesToRetrieve: ['title', 'content', 'description', 'permalink']
      }
    }).then(function (response) {
      return response && response.hits ? response.hits : [];
    });
  }

  function runSearch(term) {
    if (!term) {
      list.innerHTML = '';
      setNoResults(false, config.noResultsText);
      return;
    }

    var loader = '<li><p class="search-result">' + escapeHtml(config.loadingText) + '</p></li>';
    list.innerHTML = loader;
    setNoResults(false, config.noResultsText);

    var searchPromise = config.provider === 'algolia' ? searchAlgolia(term) : searchLocal(term);

    searchPromise
      .then(function (results) {
        renderResults(results, term);
      })
      .catch(function (error) {
        console.error('[easyhack-theme] search failed:', error);
        list.innerHTML = '';
        setNoResults(true, config.configErrorText);
      });
  }

  input.addEventListener('input', function () {
    var term = this.value.trim();

    clearTimeout(timerFlag);
    timerFlag = setTimeout(function () {
      if (term === lastTerm) {
        return;
      }

      lastTerm = term;
      runSearch(term);
    }, 300);
  });
})();
