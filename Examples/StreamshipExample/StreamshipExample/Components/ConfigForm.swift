import SwiftUI
import StreamshipSDK

struct ConfigForm: View {
    @Binding var baseURL: String
    @Binding var workspaceSlug: String
    @Binding var path: String
    @Binding var viewerToken: String
    @Binding var mode: StreamshipTheme.Mode
    @Binding var compact: Bool
    @Binding var hideBranding: Bool
    @Binding var accentHex: String

    var body: some View {
        VStack(spacing: 12) {
            Group {
                TextField("Base URL", text: $baseURL)
                TextField("Workspace Slug", text: $workspaceSlug)
                TextField("Path", text: $path)
                TextField("Viewer Token (optional)", text: $viewerToken)
                TextField("Accent Hex (optional)", text: $accentHex)
            }
            .textFieldStyle(.roundedBorder)

            Picker("Theme", selection: $mode) {
                Text("System").tag(StreamshipTheme.Mode.system)
                Text("Light").tag(StreamshipTheme.Mode.light)
                Text("Dark").tag(StreamshipTheme.Mode.dark)
            }
            .pickerStyle(.segmented)

            Toggle("Compact", isOn: $compact)
            Toggle("Hide Branding", isOn: $hideBranding)
        }
    }
}
