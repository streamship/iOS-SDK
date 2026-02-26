import Foundation

public struct StreamshipRequest: Codable, Sendable, Equatable {
    public let id: String
    public let title: String
    public let description: String?
    public let status: String?
    public let createdAt: Date?
    public let updatedAt: Date?

    public init(
        id: String,
        title: String,
        description: String? = nil,
        status: String? = nil,
        createdAt: Date? = nil,
        updatedAt: Date? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.status = status
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}
