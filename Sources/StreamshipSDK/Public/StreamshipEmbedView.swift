#if canImport(SwiftUI) && canImport(UIKit) && canImport(WebKit)
import SwiftUI

public struct StreamshipEmbedView: UIViewRepresentable {
    private var configuration: StreamshipConfiguration
    private var theme: StreamshipTheme
    private var onEvent: (StreamshipEvent) -> Void
    private var onOpenExternalURL: ((URL) -> Void)?

    public init(
        configuration: StreamshipConfiguration,
        theme: StreamshipTheme = .init(),
        onEvent: @escaping (StreamshipEvent) -> Void,
        onOpenExternalURL: ((URL) -> Void)? = nil
    ) {
        self.configuration = configuration
        self.theme = theme
        self.onEvent = onEvent
        self.onOpenExternalURL = onOpenExternalURL
    }

    public func makeUIView(context: Context) -> StreamshipWebView {
        let view = StreamshipWebView(
            configuration: configuration,
            theme: theme,
            onEvent: onEvent,
            onOpenExternalURL: onOpenExternalURL
        )
        view.backgroundColor = .clear
        return view
    }

    public func updateUIView(_ uiView: StreamshipWebView, context: Context) {
        uiView.update(configuration: configuration, theme: theme)
    }
}
#endif
