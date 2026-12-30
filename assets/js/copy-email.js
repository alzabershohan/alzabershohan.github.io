/* =========================================================================
   FILE     assets/js/copy-email.js
   WHY      One job: the "Copy email" button on the Contact page. Clipboard
            access is the only thing on this site that needs JavaScript, and
            it is an enhancement — the address is also a plain mailto link.
   LOADED   only by contact/index.html, deferred.
   READS    the address out of the page's own mailto link, so the email is
            written in one place and never duplicated in a script.
   WRITES   the text of [data-copy-status], which is role="status"
   ========================================================================= */

(function () {
  "use strict";

  var CLEAR_AFTER_MS = 3000;

  /* The mailto link is the single source of truth for the address. */
  function emailAddress() {
    var link = document.querySelector("[data-contact-email]");
    if (!link) return "";
    return (link.getAttribute("href") || "").replace(/^mailto:/, "");
  }

  function status(text) {
    document.querySelectorAll("[data-copy-status]").forEach(function (node) {
      node.textContent = text;
    });
  }

  /* Older browsers, or a page served without HTTPS, have no async clipboard.
     A hidden textarea plus execCommand still works there. */
  function legacyCopy(email) {
    var box = document.createElement("textarea");
    box.value = email;
    box.setAttribute("readonly", "");
    box.style.position = "fixed";
    box.style.top = "-1000px";
    box.style.opacity = "0";
    document.body.appendChild(box);
    box.select();
    var ok = false;
    try {
      ok = document.execCommand("copy");
    } catch (e) {
      ok = false;
    }
    document.body.removeChild(box);
    return ok;
  }

  var clearTimer;

  function report(ok) {
    status(ok ? "Copied to clipboard." : "Could not copy — select the address instead.");
    window.clearTimeout(clearTimer);
    clearTimer = window.setTimeout(function () {
      status("");
    }, CLEAR_AFTER_MS);
  }

  document.addEventListener("click", function (event) {
    if (!(event.target instanceof Element)) return;
    var button = event.target.closest("[data-copy-email]");
    if (!button) return;

    var email = emailAddress();
    if (!email) return;

    if (navigator.clipboard && navigator.clipboard.writeText) {
      navigator.clipboard.writeText(email).then(
        function () { report(true); },
        function () { report(legacyCopy(email)); }
      );
    } else {
      report(legacyCopy(email));
    }
  });
})();
