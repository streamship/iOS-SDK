#if canImport(UIKit) && canImport(WebKit)
import Foundation
import UIKit
import WebKit

final class StreamshipWebView: UIView {
    private let webView: WKWebView
    private let urlBuilder = StreamshipURLBuilder()

    private var messageBridge: WebViewMessageBridge?
    private var navigationDelegateProxy: WebViewNavigationDelegate?

    private var currentConfiguration: StreamshipConfiguration
    private var currentTheme: StreamshipTheme
    private let onEvent: (StreamshipEvent) -> Void
    private let onOpenExternalURL: ((URL) -> Void)?

    init(
        configuration: StreamshipConfiguration,
        theme: StreamshipTheme,
        onEvent: @escaping (StreamshipEvent) -> Void,
        onOpenExternalURL: ((URL) -> Void)?
    ) {
        self.currentConfiguration = configuration
        self.currentTheme = theme
        self.onEvent = onEvent
        self.onOpenExternalURL = onOpenExternalURL

        let webConfiguration = WKWebViewConfiguration()
        let userContentController = WKUserContentController()

        if let js = Bundle.module.url(forResource: "streamship-embed-bridge", withExtension: "js"),
           let source = try? String(contentsOf: js) {
            let script = WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true)
            userContentController.addUserScript(script)
        }
        userContentController.addUserScript(WebViewMessageBridge.bootstrapScript)

        webConfiguration.userContentController = userContentController
        webConfiguration.defaultWebpagePreferences.allowsContentJavaScript = true

        self.webView = WKWebView(frame: .zero, configuration: webConfiguration)

        super.init(frame: .zero)

        setupWebView()
        bind(configuration: configuration)
        loadContentIfNeeded()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    func update(configuration: StreamshipConfiguration, theme: StreamshipTheme) {
        let shouldReload = configuration != currentConfiguration || theme != currentTheme
        currentConfiguration = configuration
        currentTheme = theme
        bind(configuration: configuration)

        if shouldReload {
            loadContentIfNeeded()
        }
    }

    private func setupWebView() {
        backgroundColor = .clear
        webView.backgroundColor = .clear
        webView.scrollView.contentInsetAdjustmentBehavior = .never

        addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }

    private func bind(configuration: StreamshipConfiguration) {
        messageBridge = WebViewMessageBridge(baseURL: configuration.baseURL, onEvent: onEvent)
        navigationDelegateProxy = WebViewNavigationDelegate(
            baseURL: configuration.baseURL,
            onOpenExternalURL: onOpenExternalURL
        )

        let userContentController = webView.configuration.userContentController
        userContentController.removeScriptMessageHandler(forName: WebViewMessageBridge.handlerName)

        if let bridge = messageBridge {
            userContentController.add(bridge, name: WebViewMessageBridge.handlerName)
        }

        webView.navigationDelegate = navigationDelegateProxy
    }

    private func loadContentIfNeeded() {
        guard let url = urlBuilder.makeURL(configuration: currentConfiguration, theme: currentTheme) else {
            onEvent(StreamshipEvent(type: .error, data: ["reason": .string("Invalid embed URL")]))
            return
        }

        Logger.debug("Loading URL: \(url.absoluteString)", isEnabled: currentConfiguration.debug)
        webView.load(URLRequest(url: url))
    }
}
#endif
