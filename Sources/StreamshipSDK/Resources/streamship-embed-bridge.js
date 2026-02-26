(function () {
  if (window.__streamship_embed_post) {
    return;
  }

  window.__streamship_embed_post = function (type, data) {
    if (!window.webkit || !window.webkit.messageHandlers || !window.webkit.messageHandlers.streamship) {
      return;
    }

    window.webkit.messageHandlers.streamship.postMessage({
      type: type,
      data: data || {}
    });
  };
})();
