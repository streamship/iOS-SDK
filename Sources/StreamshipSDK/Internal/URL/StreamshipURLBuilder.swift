import Foundation

struct StreamshipURLBuilder {
    func makeURL(
        configuration: StreamshipConfiguration,
        theme: StreamshipTheme
    ) -> URL? {
        guard var components = URLComponents(
            url: configuration.baseURL,
            resolvingAgainstBaseURL: false
        ) else {
            return nil
        }

        let sanitizedWorkspace = sanitizePathComponent(configuration.workspaceSlug)
        let normalizedPath = normalizePath(configuration.path)

        let joinedPath = [sanitizedWorkspace, normalizedPath]
            .map { $0.trimmingCharacters(in: CharacterSet(charactersIn: "/")) }
            .filter { $0.isEmpty == false }
            .joined(separator: "/")

        components.path = "/\(joinedPath)"

        var queryItems = theme.asQueryItems()
        queryItems.append(contentsOf: configuration.query.map { URLQueryItem(name: $0.key, value: $0.value) })

        if let viewerToken = configuration.viewerToken, viewerToken.isEmpty == false {
            queryItems.append(URLQueryItem(name: "viewer_token", value: viewerToken))
        }

        components.queryItems = queryItems.isEmpty ? nil : queryItems
        return components.url
    }

    private func sanitizePathComponent(_ raw: String) -> String {
        raw.trimmingCharacters(in: CharacterSet(charactersIn: "/ "))
    }

    private func normalizePath(_ raw: String) -> String {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty || trimmed == "/" {
            return ""
        }
        return trimmed
    }
}
