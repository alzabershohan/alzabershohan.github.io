/* =========================================================================
   FILE     assets/js/theme.js
   WHY      Remembers light or dark and applies it before the first paint,
            so the page never flashes the wrong colour.
   LOADED   in <head>, deliberately NOT deferred: it has to run before the
            browser paints <body>. It is a few hundred bytes from the same
            origin, so it costs one cached request, not a framework.
   WRITES   localStorage "theme", and data-theme on <html>
   WITHOUT JS  the site stays on the light theme and every page still works.
   ========================================================================= */

(function () {
  "use strict";

  var KEY = "theme";
  var root = document.documentElement;
  var STORAGE_OK = true;

  function saved() {
    try {
      return localStorage.getItem(KEY);
    } catch (e) {
      /* Private mode or a blocked cookie jar. Fall back to the OS setting. */
      STORAGE_OK = false;
      return null;
    }
  }

  function osPreference() {
    return window.matchMedia && window.matchMedia("(prefers-color-scheme: dark)").matches
      ? "dark"
      : "light";
  }

  function apply(theme) {
    root.setAttribute("data-theme", theme);
    root.querySelectorAll("[data-theme-toggle]").forEach(function (btn) {
      var next = theme === "dark" ? "light" : "dark";
      btn.textContent = next === "dark" ? "Dark" : "Light";
      btn.setAttribute("aria-label", "Switch to " + next + " theme");
    });
  }

  /* 1. Paint the right theme immediately. */
  var stored = saved();
  apply(stored === "light" || stored === "dark" ? stored : osPreference());

  /* 2. Label the button once the button exists. */
  function labelButton() {
    apply(root.getAttribute("data-theme") || osPreference());
  }
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", labelButton);
  } else {
    labelButton();
  }

  /* 3. Listen once, on the document, so the handler does not depend on the
        button already existing. */
  document.addEventListener("click", function (event) {
    if (!(event.target instanceof Element)) return;
    var button = event.target.closest("[data-theme-toggle]");
    if (!button) return;

    var next = root.getAttribute("data-theme") === "dark" ? "light" : "dark";
    apply(next);
    if (STORAGE_OK) {
      try {
        localStorage.setItem(KEY, next);
      } catch (e) {
        /* Nothing to fix: the theme simply will not persist. */
      }
    }
  });
})();
