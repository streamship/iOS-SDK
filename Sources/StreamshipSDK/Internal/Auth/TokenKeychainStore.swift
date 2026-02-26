import Foundation
#if canImport(Security)
import Security
#endif

struct TokenKeychainStore {
    func load(for key: String) -> StreamshipViewerToken? {
        #if canImport(Security)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.streamship.sdk.viewer-token",
            kSecAttrAccount as String: key,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess, let data = result as? Data else {
            return nil
        }

        return try? JSONDecoder().decode(StreamshipViewerToken.self, from: data)
        #else
        return nil
        #endif
    }

    func save(_ token: StreamshipViewerToken, for key: String) {
        #if canImport(Security)
        let encoder = JSONEncoder()
        guard let data = try? encoder.encode(token) else { return }

        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.streamship.sdk.viewer-token",
            kSecAttrAccount as String: key
        ]

        SecItemDelete(baseQuery as CFDictionary)

        var addQuery = baseQuery
        addQuery[kSecValueData as String] = data
        SecItemAdd(addQuery as CFDictionary, nil)
        #endif
    }

    func delete(for key: String) {
        #if canImport(Security)
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.streamship.sdk.viewer-token",
            kSecAttrAccount as String: key
        ]
        SecItemDelete(query as CFDictionary)
        #endif
    }
}
