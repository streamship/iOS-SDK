import SwiftUI
import StreamshipSDK

struct HomeView: View {
    @State private var baseURL: String = "http://localhost:3000"
    @State private var workspaceSlug: String = "mom-clock"
    @State private var path: String = "/"
    @State private var viewerToken: String = ""
    @State private var mode: StreamshipTheme.Mode = .system
    @State private var compact: Bool = false
    @State private var hideBranding: Bool = true
    @State private var accentHex: String = "#0EA5E9"
    @State private var openEmbed = false

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Streamship")
                        .font(.largeTitle.weight(.semibold))
                    Text("Embed configuration")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    ConfigForm(
                        baseURL: $baseURL,
                        workspaceSlug: $workspaceSlug,
                        path: $path,
                        viewerToken: $viewerToken,
                        mode: $mode,
                        compact: $compact,
                        hideBranding: $hideBranding,
                        accentHex: $accentHex
                    )

                    Button("Open Embed") {
                        openEmbed = true
                    }
                    .buttonStyle(.borderedProminent)
                }
                .padding(20)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .sheet(isPresented: $openEmbed) {
                EmbedDemoView(
                    baseURL: baseURL,
                    workspaceSlug: workspaceSlug,
                    path: path,
                    viewerToken: viewerToken,
                    mode: mode,
                    compact: compact,
                    hideBranding: hideBranding,
                    accentHex: accentHex
                )
            }
        }
    }
}
