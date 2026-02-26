#if canImport(UIKit) && canImport(WebKit)
import UIKit

public final class StreamshipEmbedUIKitView: UIView {
    private let webView: StreamshipWebView
    private var currentConfiguration: StreamshipConfiguration
    private var currentTheme: StreamshipTheme

    public init(
        configuration: StreamshipConfiguration,
        theme: StreamshipTheme = .init(),
        onEvent: @escaping (StreamshipEvent) -> Void,
        onOpenExternalURL: ((URL) -> Void)? = nil
    ) {
        self.currentConfiguration = configuration
        self.currentTheme = theme
        self.webView = StreamshipWebView(
            configuration: configuration,
            theme: theme,
            onEvent: onEvent,
            onOpenExternalURL: onOpenExternalURL
        )
        super.init(frame: .zero)
        setupView()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    public func setConfiguration(
        _ configuration: StreamshipConfiguration,
        theme: StreamshipTheme? = nil
    ) {
        currentConfiguration = configuration
        if let theme {
            currentTheme = theme
        }
        webView.update(configuration: currentConfiguration, theme: currentTheme)
    }

    private func setupView() {
        addSubview(webView)
        webView.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            webView.topAnchor.constraint(equalTo: topAnchor),
            webView.leadingAnchor.constraint(equalTo: leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
    }
}
#endif
