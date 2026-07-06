import 'dart:ui_web' as ui_web;
import 'dart:html' as html;

class WebIframeResult {
  final html.IFrameElement iframe;
  final String viewType;

  WebIframeResult(this.iframe, this.viewType);
}

WebIframeResult createWebIframe(String url, int tvId, int counter) {
  final iframe = html.IFrameElement()
    ..src = url
    ..style.width = '100%'
    ..style.height = '100%'
    ..style.border = 'none'
    ..allowFullscreen = true
    ..setAttribute('allow', 'autoplay; fullscreen');

  final viewType = 'vidking-iframe-$tvId-$counter';
  ui_web.platformViewRegistry.registerViewFactory(
    viewType,
    (int viewId) => iframe,
  );

  return WebIframeResult(iframe, viewType);
}

void disposeWebIframe(dynamic iframeElement) {
  if (iframeElement != null) {
    (iframeElement as html.IFrameElement).remove();
  }
}