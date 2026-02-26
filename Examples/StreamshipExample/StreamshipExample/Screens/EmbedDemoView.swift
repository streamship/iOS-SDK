import SwiftUI
import StreamshipSDK

struct EmbedDemoView: View {
    let baseURL: String
    let workspaceSlug: String
    let path: String
    let viewerToken: String
    let mode: StreamshipTheme.Mode
    let compact: Bool
    let hideBranding: Bool
    let accentHex: String

    @Environment(\.dismiss) private var dismiss
    @State private var events: [String] = []

    private var configuration: StreamshipConfiguration {
        StreamshipConfiguration(
            workspaceSlug: workspaceSlug,
            baseURL: URL(string: baseURL) ?? URL(string: "http://localhost:3000")!,
            path: path,
            viewerToken: viewerToken.isEmpty ? nil : viewerToken,
            debug: true
        )
    }

    private var theme: StreamshipTheme {
        StreamshipTheme(
            accentHex: accentHex.isEmpty ? nil : accentHex,
            mode: mode,
            hideBranding: hideBranding,
            compact: compact
        )
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                StreamshipEmbedView(
                    configuration: configuration,
                    theme: theme,
                    onEvent: { event in
                        let line = "\(event.type.rawValue): \(event.data)"
                        events.insert(line, at: 0)
                        events = Array(events.prefix(50))
                    },
                    onOpenExternalURL: { url in
                        events.insert("external: \(url.absoluteString)", at: 0)
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                Divider()

                List(events, id: \.self) { line in
                    Text(line)
                        .font(.caption.monospaced())
                }
                .frame(height: 220)
            }
            .navigationTitle("Embed Demo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
