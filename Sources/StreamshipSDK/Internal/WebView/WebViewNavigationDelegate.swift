#if canImport(WebKit)
import Foundation
import WebKit

final class WebViewNavigationDelegate: NSObject, WKNavigationDelegate {
    private let baseURL: URL
    private let onOpenExternalURL: ((URL) -> Void)?

    init(baseURL: URL, onOpenExternalURL: ((URL) -> Void)?) {
        self.baseURL = baseURL
        self.onOpenExternalURL = onOpenExternalURL
        super.init()
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let destinationURL = navigationAction.request.url else {
            decisionHandler(.cancel)
            return
        }

        if isSameOrigin(destinationURL) {
            decisionHandler(.allow)
        } else {
            onOpenExternalURL?(destinationURL)
            decisionHandler(.cancel)
        }
    }

    private func isSameOrigin(_ url: URL) -> Bool {
        guard let left = baseURL.host, let right = url.host else {
            return false
        }
        return left.caseInsensitiveCompare(right) == .orderedSame
    }
}
#endif
