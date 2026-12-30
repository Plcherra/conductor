(function () {
  var KEY = "elpis.site.lang";

  function supported(code) {
    return code === "en" || code === "pt" || code === "es";
  }

  function detect() {
    try {
      var saved = localStorage.getItem(KEY);
      if (supported(saved)) return saved;
    } catch (e) {}
    var list = [];
    if (navigator.languages && navigator.languages.length) {
      list = Array.prototype.slice.call(navigator.languages);
    } else if (navigator.language) {
      list = [navigator.language];
    }
    for (var i = 0; i < list.length; i++) {
      var code = String(list[i] || "").toLowerCase();
      if (code.indexOf("pt") === 0) return "pt";
      if (code.indexOf("es") === 0) return "es";
      if (code.indexOf("en") === 0) return "en";
    }
    return "en";
  }

  function pageFromPath(pathname) {
    var path = pathname.replace(/\/+$/, "") || "/";
    path = path.replace(/^\/(pt|es)(?=\/|$)/, "") || "/";
    if (path === "/privacy" || path === "/terms" || path === "/contact") {
      return path;
    }
    return "/";
  }

  function localized(lang, page) {
    if (lang === "en") return page === "/" ? "/" : page;
    return page === "/" ? "/" + lang + "/" : "/" + lang + page;
  }

  window.ElpisSite = {
    remember: function (lang) {
      if (!supported(lang)) return;
      try {
        localStorage.setItem(KEY, lang);
      } catch (e) {}
    },
  };

  document.addEventListener("click", function (event) {
    var link = event.target.closest("[data-lang]");
    if (!link) return;
    window.ElpisSite.remember(link.getAttribute("data-lang"));
  });

  var htmlLang = document.documentElement.getAttribute("lang") || "en";
  var path = location.pathname;
  var prefixed = /^\/(pt|es)(\/|$)/.test(path);
  if (prefixed) return;
  if (htmlLang !== "en") return;

  var chosen = detect();
  if (chosen === "en") return;
  var next = localized(chosen, pageFromPath(path));
  if (next !== path && next !== path.replace(/\/$/, "") && next + "/" !== path) {
    location.replace(next + location.search + location.hash);
  }
})();
