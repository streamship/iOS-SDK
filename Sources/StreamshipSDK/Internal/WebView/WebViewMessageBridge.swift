#if canImport(WebKit)
import Foundation
import WebKit

final class WebViewMessageBridge: NSObject, WKScriptMessageHandler {
    static let handlerName = "streamship"

    private let baseURL: URL
    private let onEvent: (StreamshipEvent) -> Void

    init(baseURL: URL, onEvent: @escaping (StreamshipEvent) -> Void) {
        self.baseURL = baseURL
        self.onEvent = onEvent
        super.init()
    }

    static var bootstrapScript: WKUserScript {
        let source = """
        (function() {
          window.__streamship_embed_post = function(type, data) {
            if (!window.webkit || !window.webkit.messageHandlers || !window.webkit.messageHandlers.streamship) {
              return;
            }
            window.webkit.messageHandlers.streamship.postMessage({ type: type, data: data || {} });
          };
        })();
        """

        return WKUserScript(source: source, injectionTime: .atDocumentStart, forMainFrameOnly: true)
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard message.name == Self.handlerName else { return }
        guard isTrustedOrigin(message: message) else { return }

        do {
            let payloadData: Data
            if JSONSerialization.isValidJSONObject(message.body) {
                payloadData = try JSONSerialization.data(withJSONObject: message.body)
            } else if let text = message.body as? String {
                payloadData = Data(text.utf8)
            } else {
                onEvent(StreamshipEvent(type: .error, data: ["reason": .string("Invalid message body")]))
                return
            }

            onEvent(try StreamshipEventDecoder.decode(payloadData))
        } catch {
            onEvent(StreamshipEvent(type: .error, data: ["reason": .string("Failed to decode message")]))
        }
    }

    private func isTrustedOrigin(message: WKScriptMessage) -> Bool {
        guard let expectedHost = baseURL.host else { return true }
        return message.frameInfo.securityOrigin.host == expectedHost
    }
}
#endif
