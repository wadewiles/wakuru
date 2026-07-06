// Stub for mobile – no web imports, all functions are no-ops.

class WebIframeResult {
  final dynamic iframe;
  final String viewType;
  WebIframeResult(this.iframe, this.viewType);
}

WebIframeResult createWebIframe(String url, int tvId, int counter) {
  return WebIframeResult(null, '');
}

void disposeWebIframe(dynamic iframeElement) {
  // Nothing to do on mobile
}